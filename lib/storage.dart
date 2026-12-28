import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static SharedPreferences? _prefs;
  static const key = 'lab5_data';
  static String? error;

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      error = 'Хранилище недоступно. Изменения останутся только в памяти.';
    }
  }

  static Map<String, String> readFavorites() {
    try {
      final text = _prefs?.getString('lab5_favorites');
      if (text != null) return Map<String, String>.from(jsonDecode(text));
    } catch (e) {
      error = 'Не удалось прочитать избранное';
    }
    return {};
  }

  static Future<void> saveFavorites(Map<String, String> cities) async {
    try {
      final ok = await _prefs?.setString('lab5_favorites', jsonEncode(cities));
      if (ok != true) error = 'Не удалось сохранить избранное';
    } catch (e) {
      error = 'Не удалось сохранить избранное';
    }
  }

  static Map<String, dynamic>? read() {
    final text = _prefs?.getString(key);
    if (text == null) return null;
    return jsonDecode(text);
  }

  static Future<void> write(Map<String, dynamic> data) async {
    try {
      final ok = await _prefs?.setString(key, jsonEncode(data));
      if (ok != true) error = 'Не удалось сохранить данные на устройстве';
    } catch (e) {
      error = 'Не удалось сохранить данные на устройстве';
    }
  }
}
