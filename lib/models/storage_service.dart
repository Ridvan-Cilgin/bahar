import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/timestamp_entry.dart';

class StorageService {
  static const String _key = 'baharmatik_entries';

  static Future<List<TimestampEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final List decoded = jsonDecode(raw);
    return decoded.map((e) => TimestampEntry.fromJson(e)).toList();
  }

  static Future<void> saveEntries(List<TimestampEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  static Future<void> clearEntries() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
