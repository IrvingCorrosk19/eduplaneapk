import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/scan_result.dart';
import '../models/quick_discipline_action.dart';
import '../models/student_risk.dart';
import '../theme/app_theme.dart';
import '../widgets/quick_incident_dialog.dart';
import '../widgets/risk_alert_card.dart';
import '../widgets/student_id_card.dart';
import 'discipline_history_screen.dart';

/// Pantalla fija con toda la información del último escaneo: carnet completo,
/// disciplina, historial e incidentes. Al cerrar vuelve al escáner (cierra también el overlay de resultado).
class ScanStudentDetailScreen extends StatelessWidget {
  final ScanResult result;

  const ScanStudentDetailScreen({super.key, required this.result});

  static const _quickActions = [
    QuickDisciplineAction(
      label: 'Llegada tarde',
      disciplineActions: ['Llegada fuera de la hora de entrada'],
      icon: Icons.schedule,
    ),
    QuickDisciplineAction(
      label: 'Falta de respeto',
      disciplineActions: ['Uso de lenguaje inapropiado'],
      icon: Icons.warning_amber,
    ),
    QuickDisciplineAction(
      label: 'Uniforme incorrecto',
      disciplineActions: ['Uniforme Inapropiado'],
      icon: Icons.checkroom,
    ),
    QuickDisciplineAction(
      label: 'Otro incidente',
      disciplineActions: ['Otras acciones'],
      icon: Icons.more_horiz,
    ),
  ];

  void _openHistory(BuildContext context) {
    if (result.studentId == null) return;
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DisciplineHistoryScreen(
          studentId: result.studentId!,
          studentName: result.studentName,
        ),
      ),
    );
  }

  void _showQuickIncident(
    BuildContext context, {
    required String label,
    required List<String> disciplineActions,
  }) {
    if (result.studentId == null) return;
    HapticFeedback.mediumImpact();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => QuickIncidentDialog(
        studentId: result.studentId!,
        studentName: result.studentName,
        label: label,
        disciplineActions: disciplineActions,
        onSuccess: () {
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Incidente registrado'),
              backgroundColor: Colors.green.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        onCancel: () => Navigator.pop(ctx),
      ),
    );
  }

  void _continueScanning(BuildContext context) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isAllowed = result.allowed;
    final count = result.disciplineCount ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.neutralBg,
      appBar: AppBar(
        title: Text(
          result.studentName.isNotEmpty ? result.studentName : 'Detalle del escaneo',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.space20),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.space16),
            decoration: BoxDecoration(
              color: isAllowed ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(AppTheme.radius16),
              border: Border.all(
                color: isAllowed ? const Color(0xFF166534) : const Color(0xFF991B1B),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAllowed ? 'Acceso permitido' : 'Acceso denegado',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isAllowed ? const Color(0xFF166534) : const Color(0xFF991B1B),
                  ),
                ),
                if (result.message.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    result.message,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isAllowed) ...[
            const SizedBox(height: AppTheme.space20),
            StudentIdCard(result: result, compactMode: false),
            const SizedBox(height: AppTheme.space16),
            if (count >= 3)
              RiskAlertCard(
                riskLevel: StudentRisk.evaluateRisk(count),
                incidentCount: count,
                compact: false,
              ),
            if (count > 0 && count < 3)
              Container(
                padding: const EdgeInsets.all(AppTheme.space16),
                decoration: BoxDecoration(
                  color: AppTheme.warning,
                  borderRadius: BorderRadius.circular(AppTheme.radius16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                  boxShadow: AppTheme.elevatedShadow(8),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.space8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: AppTheme.space16),
                    Expanded(
                      child: Text(
                        'ATENCIÓN: $count reporte${count > 1 ? 's' : ''} disciplinario${count > 1 ? 's' : ''}',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (count == 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16, vertical: AppTheme.space12),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radius12),
                  border: Border.all(color: AppTheme.success.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: AppTheme.successDark, size: 24),
                    const SizedBox(width: AppTheme.space12),
                    Expanded(
                      child: Text(
                        'Sin reportes disciplinarios registrados',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (result.studentId != null) ...[
              const SizedBox(height: AppTheme.space20),
              Text(
                'Acciones rápidas',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: AppTheme.space12),
              Wrap(
                spacing: AppTheme.space8,
                runSpacing: AppTheme.space8,
                children: _quickActions.map((a) {
                  return Material(
                    color: AppTheme.primary.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _showQuickIncident(
                        context,
                        label: a.label,
                        disciplineActions: a.disciplineActions,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(a.icon, color: Colors.white, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              a.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppTheme.space16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openHistory(context),
                  icon: const Icon(Icons.assignment_outlined, size: 22),
                  label: const Text(
                    'Ver historial disciplinario',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(color: AppTheme.primary, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: AppTheme.space24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _continueScanning(context),
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(
                'Continuar escaneando',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.space8),
          Text(
            'Volverá a la cámara para escanear otro carnet.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: AppTheme.space24),
        ],
      ),
    );
  }
}
