import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class I18n {
  static Map<String, String> _map = {};
  static String _lang = 'ar';

  static Future<void> load(String lang) async {
    _lang = lang;
    try {
      final raw = await rootBundle.loadString('assets/translations/$lang.json');
      final decoded = json.decode(raw) as Map<String, dynamic>;
      _map = decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      _map = {};
    }
  }

  static String t(String key) => _map[key] ?? key;

  static String get lang => _lang;
}

extension I18nX on BuildContext {
  String tr(String key) => I18n.t(key);
}
