import 'package:supabase_flutter/supabase_flutter.dart';

/// Identidade pública de terceiros, resolvida no servidor
/// (`public.public_identity`, migration 20261225000042).
///
/// Fonte única para Comunidade e CLUB: apelido no lugar do nome completo
/// quando definido; foto só quando `photo_visibility` permite; usuários com
/// bloqueio (qualquer direção) não são devolvidos.
///
/// Cada linha devolvida mantém as chaves legadas (`id`, `username`,
/// `full_name`, `display_name`, `avatar_url`) para que os consumidores não
/// mudem de formato: `full_name` e `display_name` já trazem o NOME PÚBLICO.
///
/// Enquanto a migration não estiver aplicada, cai no fallback que aplica as
/// mesmas regras sobre as colunas de privacidade (sem contexto de squad:
/// foto 'squad' não sai no fallback).
class PublicIdentityDatasource {
  final SupabaseClient _client;
  const PublicIdentityDatasource(this._client);

  Future<Map<String, Map<String, dynamic>>> fetch(Iterable<String> ids) async {
    final unique = ids.where((id) => id.isNotEmpty).toSet().toList();
    if (unique.isEmpty) return {};
    try {
      final rows = await _client
          .rpc('public_identity', params: {'p_user_ids': unique}) as List;
      return {
        for (final raw in rows)
          (raw as Map)['user_id'] as String: publicIdentityRow(
            id: raw['user_id'] as String,
            username: raw['username'] as String?,
            name: raw['display_name'] as String?,
            avatarUrl: raw['avatar_url'] as String?,
          ),
      };
    } on PostgrestException catch (e) {
      if (!isMissingFunction(e)) rethrow;
      return _fallback(unique);
    }
  }

  /// Busca de perfis pelo username e pelo nome público
  /// (`public.search_public_profiles`). Com apelido, o nome completo não é
  /// pesquisável.
  Future<List<Map<String, dynamic>>> search(String term,
      {int limit = 30}) async {
    try {
      final rows = await _client.rpc('search_public_profiles',
          params: {'p_query': term, 'p_limit': limit}) as List;
      return [
        for (final raw in rows)
          publicIdentityRow(
            id: (raw as Map)['user_id'] as String,
            username: raw['username'] as String?,
            name: raw['display_name'] as String?,
            avatarUrl: raw['avatar_url'] as String?,
          ),
      ];
    } on PostgrestException catch (e) {
      if (!isMissingFunction(e)) rethrow;
      final viewer = _client.auth.currentUser?.id;
      final safe = term.replaceAll(RegExp(r'[%_,()*]'), '');
      final rows = await _client
          .from('user_profiles')
          .select(_fallbackColumns)
          .or('username.ilike.%$safe%,display_name.ilike.%$safe%,'
              'full_name.ilike.%$safe%')
          .neq('id', viewer ?? '')
          .limit(limit) as List;
      final lower = safe.toLowerCase();
      return rows
          .map((r) => resolvePublicIdentity(
              Map<String, dynamic>.from(r as Map), viewer))
          // Com apelido, o nome completo não pode ser o motivo do resultado.
          .where((r) =>
              ((r['username'] as String?) ?? '')
                  .toLowerCase()
                  .contains(lower) ||
              ((r['full_name'] as String?) ?? '').toLowerCase().contains(lower))
          .toList();
    }
  }

  static const _fallbackColumns =
      'id, username, full_name, display_name, avatar_url, photo_visibility';

  Future<Map<String, Map<String, dynamic>>> _fallback(List<String> ids) async {
    final viewer = _client.auth.currentUser?.id;
    final rows = await _client
        .from('user_profiles')
        .select(_fallbackColumns)
        .inFilter('id', ids) as List;
    return {
      for (final raw in rows)
        (raw as Map)['id'] as String:
            resolvePublicIdentity(Map<String, dynamic>.from(raw), viewer),
    };
  }

  static bool isMissingFunction(PostgrestException e) =>
      e.code == 'PGRST202' || e.code == '42883';
}

/// Linha no formato legado consumido por Comunidade/CLUB.
Map<String, dynamic> publicIdentityRow({
  required String id,
  String? username,
  String? name,
  String? avatarUrl,
}) =>
    {
      'id': id,
      'user_id': id,
      'username': username,
      'full_name': name,
      'display_name': name,
      'avatar_url': avatarUrl,
    };

/// Mesmas regras de `public.public_identity`, aplicadas no cliente apenas no
/// fallback (migration ainda não aplicada).
Map<String, dynamic> resolvePublicIdentity(
    Map<String, dynamic> row, String? viewerId) {
  final id = row['id'] as String;
  final nickname = (row['display_name'] as String?)?.trim();
  final name = (nickname != null && nickname.isNotEmpty)
      ? nickname
      : row['full_name'] as String?;
  final isSelf = viewerId != null && viewerId == id;
  final photoPublic =
      (row['photo_visibility'] as String? ?? 'public') == 'public';
  return publicIdentityRow(
    id: id,
    username: row['username'] as String?,
    name: name,
    avatarUrl: (isSelf || photoPublic) ? row['avatar_url'] as String? : null,
  );
}

/// Sobrepõe a identidade pública a linhas que já trazem nome/foto de outra
/// fonte (rankings, participantes). Linhas sem identidade (ex.: bloqueio)
/// perdem nome completo e foto.
List<Map<String, dynamic>> overlayPublicIdentity(
  List<Map<String, dynamic>> rows,
  Map<String, Map<String, dynamic>> identities, {
  String idKey = 'user_id',
  String nameKey = 'full_name',
  String avatarKey = 'avatar_url',
}) =>
    [
      for (final row in rows)
        {
          ...row,
          nameKey: identities[row[idKey]?.toString()]?['full_name'],
          avatarKey: identities[row[idKey]?.toString()]?['avatar_url'],
          if (row.containsKey('username'))
            'username': identities[row[idKey]?.toString()]?['username'] ??
                row['username'],
        }
    ];
