import 'package:shared_preferences/shared_preferences.dart';

class Cachehelper {
  static late SharedPreferences preferences; // because is

  static initCacheHelper() async {
    preferences = await SharedPreferences.getInstance();
  }

  //setMethods

  static Future<void> setDoubleValue({
    required String key,
    required double value,
  }) async {
    await preferences.setDouble(key, value);
  }

  static Future<void> setIntValue({
    required String key,
    required int value,
  }) async {
    await preferences.setInt(key, value);
  }

  static Future<void> setStringValue({
    required String key,
    required String value,
  }) async {
    await preferences.setString(key, value);
  }

  static Future<void> setBoolValue({
    required String key,
    required bool value,
  }) async {
    await preferences.setBool(key, value);
  }

  static Future<void> setStringListValue({
    required String key,
    required List<String> value,
  }) async {
    await preferences.setStringList(key, value);
  }

  static Future<void> setValue({
    required String key,
    required dynamic value,
  }) async {
    if (value is int) {
      setIntValue(key: key, value: value);
    } else if (value is String) {
      setStringValue(key: key, value: value);
    } else if (value is double) {
      setDoubleValue(key: key, value: value);
    } else if (value is bool) {
      setBoolValue(key: key, value: value);
    } else if (value is List<String>) {
      setStringListValue(key: key, value: value);
    }
  }

  static dynamic getValue({required String key}) {
    return preferences.get(key);
  }

  static dynamic removeValue({required String key}) {
    return preferences.remove(key);
  }
  static List<String> getStringListValue({required String key}) {
    return preferences.getStringList(key) ?? <String>[];
  }

  static dynamic removeAllData() {
    return preferences.clear();
  }
}
