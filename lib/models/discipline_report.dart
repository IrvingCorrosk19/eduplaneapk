import 'dart:convert';

class DisciplineReport {
  final String? id;
  final String date;
  final String time;
  final String type;
  final String category;
  final String status;
  final String description;
  final String? documents;
  final String teacher;
  final String? subjectName;
  final List<String> disciplineActions;
  final String? reportTeacherId;

  DisciplineReport({
    this.id,
    required this.date,
    required this.time,
    required this.type,
    required this.category,
    required this.status,
    required this.description,
    this.documents,
    required this.teacher,
    this.subjectName,
    this.disciplineActions = const [],
    this.reportTeacherId,
  });

  static List<String> _parseActions(dynamic raw) {
    if (raw == null) return [];
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
        }
      } catch (_) {}
    }
    return [];
  }

  factory DisciplineReport.fromJson(Map<String, dynamic> json) {
    return DisciplineReport(
      id: json['id']?.toString(),
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      documents: json['documents']?.toString(),
      teacher: json['teacher']?.toString() ?? '',
      subjectName: json['subjectName']?.toString(),
      disciplineActions: _parseActions(json['disciplineActionsJson']),
      reportTeacherId: json['reportTeacherId']?.toString(),
    );
  }
}
