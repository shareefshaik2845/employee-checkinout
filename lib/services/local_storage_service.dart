import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/attendance_record.dart';

class LocalStorageService {
  static const String _key = 'attendance_records';

  // Save record
  static Future<void> saveRecord(AttendanceRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> records = prefs.getStringList(_key) ?? [];
    records.add(jsonEncode(record.toJson()));
    await prefs.setStringList(_key, records);
  }

  // Get all records
  static Future<List<AttendanceRecord>> getRecords() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> records = prefs.getStringList(_key) ?? [];

    return records
        .map((r) => AttendanceRecord.fromJson(jsonDecode(r)))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // Clear records
  static Future<void> clearRecords() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
