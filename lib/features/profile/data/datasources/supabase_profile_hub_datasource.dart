import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Queries do Profile HUB v2. Substitui os acessos diretos a `Supabase.instance`
/// que a tela antiga fazia (XP, ranking, conquistas, upload de foto).
class SupabaseProfileHubDatasource {
  final SupabaseClient _client;
  const SupabaseProfileHubDatasource(this._client);

  String get uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const AuthException('Sessão expirada.');
    return id;
  }

  static const _baseColumns = 'id, full_name, username, avatar_url, email';

  /// Lê o perfil. Se a coluna `bio` ainda não existir, repete sem ela e
  /// devolve `bio_supported = false`.
  Future<Map<String, dynamic>> identity() async {
    try {
      final row = await _client
          .from('user_profiles')
          .select('$_baseColumns, bio')
          .eq('id', uid)
          .single();
      return {...row, 'bio_supported': true};
    } on PostgrestException catch (e) {
      if (!isMissingColumn(e)) rethrow;
      final row = await _client
          .from('user_profiles')
          .select(_baseColumns)
          .eq('id', uid)
          .single();
      return {...row, 'bio_supported': false};
    }
  }

  static bool isMissingColumn(PostgrestException e) =>
      e.code == '42703' ||
      e.code == 'PGRST204' ||
      (e.message.contains('bio') && e.message.contains('column'));

  Future<Map<String, dynamic>> updateIdentity(
      Map<String, dynamic> updates, {required bool withBio}) async {
    final row = await _client
        .from('user_profiles')
        .update({...updates, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', uid)
        .select(withBio ? '$_baseColumns, bio' : _baseColumns)
        .single();
    return {...row, 'bio_supported': withBio};
  }

  Future<bool> isUsernameAvailable(String username) async {
    final row = await _client
        .from('user_profiles')
        .select('id')
        .eq('username', username)
        .neq('id', uid)
        .maybeSingle();
    return row == null;
  }

  Future<String> uploadAvatar(Uint8List bytes, String extension) async {
    final id = uid;
    final path = '$id/profile.$extension';
    await _client.storage.from('Images').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            cacheControl: '3600',
            upsert: true,
            metadata: {'user_id': id},
          ),
        );
    final url = _client.storage.from('Images').getPublicUrl(path);
    // Cache-buster: a URL pública é a mesma a cada upload.
    final versioned = '$url?v=${DateTime.now().millisecondsSinceEpoch}';
    await _client.from('user_profiles').update({'avatar_url': versioned}).eq('id', id);
    return versioned;
  }

  Future<void> removeAvatar() async {
    await _client.from('user_profiles').update({'avatar_url': null}).eq('id', uid);
  }

  Future<Map<String, dynamic>?> ranking(String userId) => _client
      .schema('bldr_club')
      .from('club_ranking')
      .select('xp_total, current_level')
      .eq('user_id', userId)
      .maybeSingle();

  Future<List<dynamic>> rankingTop() async => await _client
      .schema('bldr_club')
      .from('club_ranking')
      .select('user_id, xp_total')
      .eq('ranking_visible', true)
      .order('xp_total', ascending: false)
      .limit(200) as List<dynamic>;

  Future<List<dynamic>> achievementCatalog() async => await _client
      .from('achievements')
      .select('name, icon_name, category')
      .order('category') as List<dynamic>;

  Future<List<dynamic>> unlockedAchievements(String userId) async =>
      await _client
          .from('user_achievements')
          .select('achievement_name')
          .eq('user_id', userId) as List<dynamic>;

  Future<List<dynamic>> followList(String userId, String kind, int limit,
          {DateTime? beforeAt, String? beforeId}) async =>
      await _client.rpc('follow_list', params: {
        'p_user': userId,
        'p_kind': kind,
        'p_limit': limit,
        'p_before_at': beforeAt?.toUtc().toIso8601String(),
        'p_before_id': beforeId,
      }) as List<dynamic>;
}
