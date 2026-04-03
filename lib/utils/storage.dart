import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt');
  }

  /// Obtiene el userId del token actual (formato: base64(userId:email:timestamp)).
  static Future<String?> getUserIdFromToken() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return null;
    try {
      final decoded = base64Decode(token);
      final str = utf8.decode(decoded);
      final parts = str.split(':');
      return parts.isNotEmpty ? parts[0] : null;
    } catch (_) {
      return null;
    }
  }
}
