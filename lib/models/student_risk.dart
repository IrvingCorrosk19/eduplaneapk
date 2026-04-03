/// Risk level for students with multiple incidents.
enum RiskLevel {
  normal,
  warning,
  high,
}

/// Student with incident risk assessment.
class StudentRisk {
  final String studentId;
  final String studentName;
  final String grade;
  final String group;
  final int incidentCount;
  final DateTime? lastIncidentDate;
  final RiskLevel riskLevel;
  final String? photoUrl;

  const StudentRisk({
    required this.studentId,
    required this.studentName,
    required this.grade,
    required this.group,
    required this.incidentCount,
    this.lastIncidentDate,
    required this.riskLevel,
    this.photoUrl,
  });

  /// Evaluates risk from incident count.
  /// Rules: 3+ incidents → warning, 5+ → high.
  static RiskLevel evaluateRisk(int incidentCount, {int? incidentsInLast7Days}) {
    if (incidentCount >= 5) return RiskLevel.high;
    final recent = incidentsInLast7Days ?? incidentCount;
    if (recent >= 3 || incidentCount >= 3) return RiskLevel.warning;
    return RiskLevel.normal;
  }
}
