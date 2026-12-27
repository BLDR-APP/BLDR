import 'package:supabase_flutter/supabase_flutter.dart';

/// Únicas queries da Frente Esportes V2. Toda leitura filtra pelo usuário
/// autenticado além da RLS (`auth.uid() = user_id`, migration 051).
class SupabaseSportsDatasource {
  final SupabaseClient _client;
  SupabaseSportsDatasource(this._client);

  String? get currentUserId => _client.auth.currentUser?.id;

  SupabaseQueryBuilder _t(String table) => _client.schema('bldr_club').from(table);

  static const int _pageLimit = 500;

  Future<List<Map<String, dynamic>>> gpsActivities(String uid, DateTime since) async =>
      List<Map<String, dynamic>>.from(await _t('user_activities')
          .select('id, title, distance_meters, duration_seconds, route_data, created_at, activity_type')
          .eq('user_id', uid)
          .gte('created_at', since.toUtc().toIso8601String())
          .order('created_at', ascending: false)
          .limit(_pageLimit));

  Future<List<Map<String, dynamic>>> matchSessions(String uid, DateTime since) async =>
      List<Map<String, dynamic>>.from(await _t('match_sessions')
          .select('id, modality, result, sets, intensity, duration_sec, played_at')
          .eq('user_id', uid)
          .gte('played_at', since.toUtc().toIso8601String())
          .order('played_at', ascending: false)
          .limit(_pageLimit));

  Future<List<Map<String, dynamic>>> roundSessions(String uid, DateTime since) async =>
      List<Map<String, dynamic>>.from(await _t('round_sessions')
          .select('id, modality, rounds_planned, rounds_completed, round_sec, rest_sec, work_sec, total_sec, played_at')
          .eq('user_id', uid)
          .gte('played_at', since.toUtc().toIso8601String())
          .order('played_at', ascending: false)
          .limit(_pageLimit));

  Future<void> insertGps(Map<String, dynamic> row) => _t('user_activities').insert(row);

  /// Idempotente: (user_id, client_id) único → reenvio é ignorado.
  Future<void> upsertRound(Map<String, dynamic> row) => _t('round_sessions')
      .upsert(row, onConflict: 'user_id,client_id', ignoreDuplicates: true);

  Future<void> delete(String table, String uid, String id) =>
      _t(table).delete().eq('user_id', uid).eq('id', id);

  Future<void> insertXpEvent(String uid, int delta, String reason) =>
      _t('xp_events').insert({'user_id': uid, 'delta': delta, 'reason': reason});

  Future<void> addXp(String uid, int amount, String source) => _client.rpc(
      'add_xp_to_user',
      params: {'p_user_id': uid, 'p_xp_amount': amount, 'p_source': source});

  // Agenda
  static const _scheduleCols =
      'id, kind, title, scheduled_at, duration_min, notes, goal_meters, status, completed_at';

  Future<List<Map<String, dynamic>>> schedule(String uid, DateTime from, DateTime to) async =>
      List<Map<String, dynamic>>.from(await _t('sport_schedule')
          .select(_scheduleCols)
          .eq('user_id', uid)
          .gte('scheduled_at', from.toUtc().toIso8601String())
          .lt('scheduled_at', to.toUtc().toIso8601String())
          .order('scheduled_at'));

  Future<Map<String, dynamic>> insertSchedule(Map<String, dynamic> row) async =>
      Map<String, dynamic>.from(
          await _t('sport_schedule').insert(row).select(_scheduleCols).single());

  Future<Map<String, dynamic>> updateSchedule(
          String uid, String id, Map<String, dynamic> row) async =>
      Map<String, dynamic>.from(await _t('sport_schedule')
          .update(row)
          .eq('user_id', uid)
          .eq('id', id)
          .select(_scheduleCols)
          .single());

  // Favoritas
  Future<List<Map<String, dynamic>>> favorites(String uid) async =>
      List<Map<String, dynamic>>.from(
          await _t('route_favorites').select('activity_id').eq('user_id', uid));

  Future<void> addFavorite(String uid, String activityId) => _t('route_favorites')
      .upsert({'user_id': uid, 'activity_id': activityId},
          onConflict: 'user_id,activity_id', ignoreDuplicates: true);

  Future<void> removeFavorite(String uid, String activityId) => _t('route_favorites')
      .delete()
      .eq('user_id', uid)
      .eq('activity_id', activityId);
}
