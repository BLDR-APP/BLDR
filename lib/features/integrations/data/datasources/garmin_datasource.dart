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
}
