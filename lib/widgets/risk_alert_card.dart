import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/student_risk.dart';
import '../theme/app_theme.dart';

class RiskAlertCard extends StatelessWidget {
  final RiskLevel riskLevel;
  final int incidentCount;
  final bool compact;

  const RiskAlertCard({
    super.key,
    required this.riskLevel,
    required this.incidentCount,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isHigh = riskLevel == RiskLevel.high;
    final bgColor = isHigh ? AppTheme.danger : AppTheme.warning;
    final title = isHigh ? '🚨 ALTO NIVEL DE INCIDENTES' : '⚠ ESTUDIANTE EN OBSERVACIÓN';
    return Container(
      padding: EdgeInsets.all(compact ? AppTheme.space12 : AppTheme.space16),
      decoration: BoxDecoration(
        color: bgColor,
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
            child: Icon(
              isHigh ? Icons.warning_rounded : Icons.warning_amber_rounded,
              color: Colors.white,
              size: compact ? 24 : 28,
            ),
          ),
          const SizedBox(width: AppTheme.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$incidentCount incidente${incidentCount > 1 ? 's' : ''} registrado${incidentCount > 1 ? 's' : ''}',
                  style: GoogleFonts.inter(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: compact ? 12 : 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
