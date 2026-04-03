import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/scan_result.dart';

class IdCardApi {
  // Cambiar a true para usar localhost, false para producción (Render)
  static const bool useLocalhost = false;
  
  // URL local (cuando el backend corre en tu PC)
  // Para dispositivo físico: IP de tu PC en la red (ipconfig | Select-String "IPv4")
  static const String localUrl = "http://192.168.0.14:5172";
  // Para emulador Android: "http://10.0.2.2:5172"
  
  // URL de producción
  static const String productionUrl = "https://eduplaner.net";
  
  static String get baseUrl => useLocalhost ? localUrl : productionUrl;

  static Future<String> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/api/auth/login');
    final res = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': email,
            'password': password,
            'client': 'scanner', // Solo inspector y teacher pueden acceder (validado en backend)
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json['token'] ?? json['accessToken'] ?? '';
    } else if (res.statusCode == 401) {
      throw LoginException.unauthorized();
    } else if (res.statusCode == 403) {
      String msg = 'Solo Inspector o Docente pueden usar esta aplicación.';
      try {
        final json = jsonDecode(res.body) as Map<String, dynamic>?;
        if (json != null && json['message'] != null) {
          msg = json['message'] as String;
        }
      } catch (_) {}
      throw LoginException.forbidden(msg);
    } else {
      throw LoginException.server('${res.statusCode}', res.body);
    }
  }

  static Future<ScanResult> scan(String token, String jwt) async {
    final res = await http.post(
      Uri.parse('$baseUrl/StudentIdCard/api/scan'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $jwt'
      },
      body: jsonEncode({
        'token': token,
        'scanType': 'entry',
        'scannedBy': '00000000-0000-0000-0000-000000000000'
      }),
    );

    if (res.statusCode == 200) {
      return ScanResult.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('Error al escanear: ${res.statusCode} - ${res.body}');
    }
  }
}

enum LoginExceptionType { unauthorized, forbidden, noConnection, server }

class LoginException implements Exception {
  final LoginExceptionType type;
  final String detail;
  LoginException._(this.type, this.detail);
  factory LoginException.unauthorized() =>
      LoginException._(LoginExceptionType.unauthorized, 'Credenciales inválidas.');
  factory LoginException.forbidden(String message) =>
      LoginException._(LoginExceptionType.forbidden, message);
  factory LoginException.noConnection(String message) =>
      LoginException._(LoginExceptionType.noConnection, message);
  factory LoginException.server(String code, String body) =>
      LoginException._(LoginExceptionType.server, 'Error $code: $body');
  @override
  String toString() => detail;
}
