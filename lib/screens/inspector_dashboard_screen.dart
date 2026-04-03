import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/student_risk.dart';
import '../theme/app_theme.dart';

/// Inspector dashboard with operational metrics and lists.
/// Stats (scanned, incidents, denied) and atRiskStudents are passed from ScanScreen (session data).
class InspectorDashboardScreen extends StatelessWidget {
  final int scannedCount;
  final int incidentsCount;
  final int deniedCount;
  final List<StudentRisk> atRiskStudents;

  const InspectorDashboardScreen({
    super.key,
    this.scannedCount = 0,
    this.incidentsCount = 0,
    this.deniedCount = 0,
    this.atRiskStudents = const [],
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width > 600 ? 600.0 : null;

    return Scaffold(
      backgroundColor: AppTheme.neutralBg,
      appBar: AppBar(
        title: Text(
          'Panel del Inspector',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.space16),
        child: Center(
          child: ConstrainedBox(
            constraints: maxWidth != null ? BoxConstraints(maxWidth: maxWidth) : const BoxConstraints(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Metric cards
                _MetricCards(
                  scannedCount: scannedCount,
                  incidentsCount: incidentsCount,
                  deniedCount: deniedCount,
                ),
                const SizedBox(height: AppTheme.space24),
                // Estudiantes en observación (3+ incidentes)
                if (atRiskStudents.isNotEmpty) ...[
                  _SectionTitle(title: 'Estudiantes en observación'),
                  const SizedBox(height: AppTheme.space8),
                  _AtRiskStudentsList(students: atRiskStudents),
                  const SizedBox(height: AppTheme.space24),
                ],
                // Incidentes recientes
                _SectionTitle(title: 'Incidentes recientes'),
                const SizedBox(height: AppTheme.space8),
                _RecentIncidentsPlaceholder(),
                const SizedBox(height: AppTheme.space24),
                // Estudiantes con más reportes
                _SectionTitle(title: 'Estudiantes con más reportes'),
                const SizedBox(height: AppTheme.space8),
                _TopStudentsPlaceholder(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTheme.titleMedium.copyWith(
        color: AppTheme.primary,
        fontSize: 18,
      ),
    );
  }
}

class _MetricCards extends StatelessWidget {
  final int scannedCount;
  final int incidentsCount;
  final int deniedCount;

  const _MetricCards({
    required this.scannedCount,
    required this.incidentsCount,
    required this.deniedCount,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 400;
        return isNarrow
            ? Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _MetricCard(icon: Icons.person, label: 'Escaneados', value: scannedCount, color: AppTheme.primary)),
                      const SizedBox(width: AppTheme.space8),
                      Expanded(child: _MetricCard(icon: Icons.warning_amber_rounded, label: 'Incidentes', value: incidentsCount, color: AppTheme.warning)),
                    ],
                  ),
                  const SizedBox(height: AppTheme.space8),
                  Row(
                    children: [
                      Expanded(child: _MetricCard(icon: Icons.block, label: 'Denegados', value: deniedCount, color: AppTheme.danger)),
                      const Spacer(),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.person,
                      label: 'Estudiantes escaneados',
                      value: scannedCount,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.warning_amber_rounded,
                      label: 'Incidentes',
                      value: incidentsCount,
                      color: AppTheme.warning,
                    ),
                  ),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.block,
                      label: 'Denegados',
                      value: deniedCount,
                      color: AppTheme.danger,
                    ),
                  ),
                ],
              );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: AppTheme.space12),
          Text(
            '$value',
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: AppTheme.space4),
          Text(
            label,
            style: AppTheme.caption.copyWith(
              color: Colors.grey.shade600,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _RecentIncidentsPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _EmptyListCard(
      icon: Icons.report_outlined,
      message: 'Los incidentes recientes se mostrarán aquí cuando el backend lo soporte.',
    );
  }
}

class _AtRiskStudentsList extends StatelessWidget {
  final List<StudentRisk> students;

  const _AtRiskStudentsList({required this.students});

  @override
  Widget build(BuildContext context) {
    final displayList = students.take(5).toList();
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius16),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: displayList.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: Colors.grey.shade200,
          indent: 72,
          endIndent: AppTheme.space16,
        ),
        itemBuilder: (context, i) {
          final s = displayList[i];
          return _AtRiskStudentTile(student: s);
        },
      ),
    );
  }
}

class _AtRiskStudentTile extends StatelessWidget {
  final StudentRisk student;

  const _AtRiskStudentTile({required this.student});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space16,
        vertical: AppTheme.space12,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radius12),
            child: student.photoUrl != null && student.photoUrl!.isNotEmpty
                ? Image.network(
                    student.photoUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _placeholderAvatar(),
                  )
                : _placeholderAvatar(),
          ),
          const SizedBox(width: AppTheme.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  student.studentName,
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${student.grade} - ${student.group}',
                  style: AppTheme.caption.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: student.riskLevel == RiskLevel.high
                  ? AppTheme.danger.withValues(alpha: 0.15)
                  : AppTheme.warning.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppTheme.radius8),
            ),
            child: Text(
              '${student.incidentCount}',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: student.riskLevel == RiskLevel.high
                    ? AppTheme.danger
                    : AppTheme.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderAvatar() {
    return Container(
      width: 48,
      height: 48,
      color: Colors.grey.shade200,
      child: Icon(Icons.person, size: 28, color: Colors.grey.shade500),
    );
  }
}

class _TopStudentsPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _EmptyListCard(
      icon: Icons.people_outline,
      message: 'El top de estudiantes con más reportes aparecerá aquí cuando el backend lo soporte.',
    );
  }
}

class _EmptyListCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyListCard({
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius16),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: AppTheme.space12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTheme.bodyMedium.copyWith(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
