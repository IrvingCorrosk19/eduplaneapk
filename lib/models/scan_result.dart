class ScanResult {
  final bool allowed;
  final String message;
  final String studentName;
  final String grade;
  final String group;
  final String? studentId;
  final int? disciplineCount;
  final String? studentPhotoUrl;
  final String? schoolName;
  final String? studentCode;
  final String? shiftName;
  final String? counselorName;
  final bool isStudentAccountActive;

  ScanResult({
    required this.allowed,
    required this.message,
    required this.studentName,
    required this.grade,
    required this.group,
    this.studentId,
    this.disciplineCount,
    this.studentPhotoUrl,
    this.schoolName,
    this.studentCode,
    this.shiftName,
    this.counselorName,
    this.isStudentAccountActive = false,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) => ScanResult(
        allowed: json['allowed'] ?? false,
        message: json['message'] ?? '',
        studentName: json['studentName'] ?? '',
        grade: json['grade'] ?? '',
        group: json['group'] ?? '',
        studentId: json['studentId']?.toString(),
        disciplineCount: json['disciplineCount'] is int
            ? (json['disciplineCount'] as int).clamp(0, 9999)
            : (json['disciplineCount'] != null
                ? (int.tryParse(json['disciplineCount'].toString()) ?? 0).clamp(0, 9999)
                : null),
        studentPhotoUrl: json['studentPhotoUrl']?.toString(),
        schoolName: json['schoolName']?.toString(),
        studentCode: json['studentCode']?.toString(),
        shiftName: json['shiftName']?.toString(),
        counselorName: json['counselorName']?.toString(),
        isStudentAccountActive: json['isStudentAccountActive'] == true,
      );
}
