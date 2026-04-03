import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/discipline_report.dart';
import 'id_card_api.dart';

class DisciplineService {
  static String get baseUrl => IdCardApi.baseUrl;

  static Future<bool> createDisciplineReport({
    required String studentId,
    required String teacherId,
    required String jwt,
    required String description,
    required String category,
    required String reportType,
    required String status,
    required List<String> disciplineActions,
    DateTime? date,
    File? attachment,
    String subjectId = '',
    String groupId = '',
    String gradeLevelId = '',
  }) async {
    if (disciplineActions.isEmpty) {
      throw Exception('Debe indicar al menos una acción observada');
    }
    final now = date ?? DateTime.now();
    final dateStr = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final horaStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final uri = Uri.parse('$baseUrl/DisciplineReport/CreateWithFiles');
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $jwt';

    request.fields['StudentId'] = studentId;
    request.fields['TeacherId'] = teacherId;
    request.fields['Date'] = dateStr;
    request.fields['Hora'] = horaStr;
    request.fields['ReportType'] = reportType;
    request.fields['Status'] = status;
    request.fields['Description'] = description;
    request.fields['Category'] = category;
    request.fields['DisciplineActionsJson'] = jsonEncode(disciplineActions);

    if (subjectId.isNotEmpty) {
      request.fields['SubjectId'] = subjectId;
    }
    if (groupId.isNotEmpty) {
      request.fields['GroupId'] = groupId;
    }
    if (gradeLevelId.isNotEmpty) {
      request.fields['GradeLevelId'] = gradeLevelId;
    }

    if (attachment != null && await attachment.exists()) {
      final stream = http.ByteStream(attachment.openRead());
      final length = await attachment.length();
      final multipartFile = http.MultipartFile(
        'Documents',
        stream,
        length,
        filename: attachment.path.replaceAll(r'\', '/').split('/').last,
      );
      request.files.add(multipartFile);
    }

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
      onTimeout: () => throw Exception('Tiempo de espera agotado. Revise la conexión.'),
    );
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        final body = response.body.trim();
        if (body.isEmpty) return true;
        final json = jsonDecode(body) as Map<String, dynamic>;
        if (json['success'] == true) return true;
        throw Exception(json['error']?.toString() ?? 'Error al crear el reporte');
      } on FormatException {
        return true;
      } catch (e) {
        if (e is Exception) rethrow;
        return true;
      }
    } else {
      String errorMsg = 'Error al crear el reporte: ${response.statusCode}';
      try {
        final body = response.body.trim();
        if (body.isNotEmpty) {
          final json = jsonDecode(body) as Map<String, dynamic>;
          final err = json['error']?.toString();
          if (err != null && err.isNotEmpty) errorMsg = err;
        }
      } catch (_) {}
      if (response.statusCode == 401) {
        errorMsg = 'No autorizado. Inicie sesión nuevamente.';
      } else if (response.statusCode == 403) {
        errorMsg = 'No tiene permisos para registrar reportes.';
      }
      throw Exception(errorMsg);
    }
  }

  static Future<List<DisciplineReport>> getStudentDiscipline(
    String studentId,
    String jwt,
  ) async {
    final uri = Uri.parse(
      '$baseUrl/DisciplineReport/GetVisibleDisciplineInfo?studentId=$studentId',
    );
    final res = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $jwt',
      },
    ).timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw Exception('Tiempo de espera agotado. Revise la conexión.'),
    );

    if (res.statusCode == 200) {
      try {
        final dynamic body = jsonDecode(res.body);
        if (body is List) {
          return body
              .map((e) => DisciplineReport.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
      return [];
    } else if (res.statusCode == 401) {
      throw Exception('No autorizado. Inicie sesión nuevamente.');
    } else if (res.statusCode == 403) {
      throw Exception('No tiene permisos para ver la información de disciplina.');
    } else {
      throw Exception('Error al obtener historial: ${res.statusCode} - ${res.body}');
    }
  }
}
