import 'package:supabase_flutter/supabase_flutter.dart';

/// Chamadas à Edge Function `garmin-auth` (tokens nunca chegam ao app).
class GarminDatasource {
  final SupabaseClient _client;
  const GarminDatasource(this._client);

  Future<Map<String, dynamic>> call(String action,
      [Map<String, dynamic> extra = const {}]) async {
    final res = await _client.functions
        .invoke('garmin-auth', body: {'action': action, ...extra});
    final data = res.data;
    return data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
  }

  String? get userId => _client.auth.currentUser?.id;

  /// `garmin_health_summaries` (RLS: só o próprio usuário) + filtro explícito.
  Future<List<Map<String, dynamic>>> healthSummaries(
      String userId, String fromDate, String toDate) async {
    final rows = await _client
        .from('garmin_health_summaries')
        .select('user_id, summary_type, calendar_date, metrics')
        .eq('user_id', userId)
        .gte('calendar_date', fromDate)
        .lte('calendar_date', toDate)
        .order('calendar_date', ascending: true)
        .limit(400);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> aiConsent(String userId,
      {String purpose = 'havok_personalized_inference'}) async {
    final row = await _client
        .from('wearable_ai_consents')
        .select('policy_version, granted_at, revoked_at')
        .eq('user_id', userId)
        .eq('provider', 'garmin')
        .eq('purpose', purpose)
        .maybeSingle();
    return row == null ? null : Map<String, dynamic>.from(row);
  }

  Future<void> upsertAiConsent(String userId,
      {required bool granted,
      required String policyVersion,
      String purpose = 'havok_personalized_inference'}) async {
    final now = DateTime.now().toUtc().toIso8601String();
    if (granted) {
      await _client.from('wearable_ai_consents').upsert({
        'user_id': userId,
        'provider': 'garmin',
        'purpose': purpose,
        'policy_version': policyVersion,
        'granted_at': now,
        'revoked_at': null,
        'updated_at': now,
      }, onConflict: 'user_id,provider,purpose');
    } else {
      await _client
          .from('wearable_ai_consents')
          .update({'revoked_at': now, 'updated_at': now})
          .eq('user_id', userId)
          .eq('provider', 'garmin')
          .eq('purpose', purpose);
    }
  }
}
