import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TrackerStorage {
  static const _prefix = 'tracker_';

  // ── BLDR RUN modality ──────────────────────────────────────────────
  static const _runModalityKey = '${_prefix}run_modality';

  static Future<String> getRunModality() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_runModalityKey) ?? 'corrida';
  }

  static Future<void> saveRunModality(String modality) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_runModalityKey, modality);
  }

  // ── Round Timer settings ───────────────────────────────────────────
  static String _roundSettingsKey(String modality) =>
      '${_prefix}round_settings_$modality';

  static Future<Map<String, dynamic>> getRoundSettings(String modality) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_roundSettingsKey(modality));
    if (raw == null) return {'roundMins': 3, 'restMins': 1, 'numRounds': 6};
    return Map<String, dynamic>.from(json.decode(raw));
  }

  static Future<void> saveRoundSettings(
      String modality, int roundMins, int restMins, int numRounds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roundSettingsKey(modality),
        json.encode({'roundMins': roundMins, 'restMins': restMins, 'numRounds': numRounds}));
  }

  // ── Session history ─────────────────────────────────────────────────
  static String _historyKey(String trackerType) =>
      '${_prefix}history_$trackerType';

  static Future<List<Map<String, dynamic>>> getHistory(String trackerType) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey(trackerType));
    if (raw == null) return [];
    final List decoded = json.decode(raw);
    return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> saveSession(
      String trackerType, Map<String, dynamic> session) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory(trackerType);
    history.insert(0, {...session, 'savedAt': DateTime.now().toIso8601String()});
    // Keep last 50 sessions per tracker
    if (history.length > 50) history.removeRange(50, history.length);
    await prefs.setString(_historyKey(trackerType), json.encode(history));
  }
}
