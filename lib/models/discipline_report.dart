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
  });

  factory DisciplineReport.fromJson(Map<String, dynamic> json) {
    return DisciplineReport(
      id: json['id']?.toString(),
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      type: json['type'] ?? '',
      category: json['category'] ?? '',
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      documents: json['documents']?.toString(),
      teacher: json['teacher'] ?? '',
      subjectName: json['subjectName']?.toString(),
    );
  }
}
