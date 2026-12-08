import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Storage keys covering all persisted game state slices (NFR-DAT-01).
abstract final class StorageKeys {
  static const String pets = 'piaraku.pets';
  static const String clockHour = 'piaraku.clock_hour';
  static const String hasStarted = 'piaraku.has_started';
  static const String transactions = 'piaraku.transactions';
  static const String inventory = 'piaraku.inventory';
  static const String activeExpeditions = 'piaraku.active_expeditions';
  static const String pendingRewards = 'piaraku.pending_rewards';
  static const String claimedExpeditionCount =
      'piaraku.claimed_expedition_count';
  static const String achievements = 'piaraku.achievements';
  static const String purchaseLog = 'piaraku.purchase_log';
}

/// Local key-value persistence service wrapping shared_preferences (Section 3.2).
class StorageService {
  StorageService(SharedPreferences prefs) : _prefs = prefs;

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  int? getInt(String key) => _prefs.getInt(key);

  Future<bool> setInt(String key, int value) => _prefs.setInt(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);

  Map<String, dynamic>? getJsonMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<bool> setJsonMap(String key, Map<String, dynamic> value) =>
      _prefs.setString(key, jsonEncode(value));

  List<Map<String, dynamic>>? getJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      if (decoded.any((entry) => entry is! Map<String, dynamic>)) return null;
      return decoded.cast<Map<String, dynamic>>();
    } on FormatException {
      return null;
    }
  }

  Future<bool> setJsonList(String key, List<Map<String, dynamic>> value) =>
      _prefs.setString(key, jsonEncode(value));

  Future<bool> remove(String key) => _prefs.remove(key);

  Future<bool> clearAll() => _prefs.clear();
}
