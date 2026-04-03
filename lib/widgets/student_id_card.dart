import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/scan_result.dart';
import '../services/id_card_api.dart';
import '../theme/app_theme.dart';

/// Premium digital student ID card for institutional display.
/// Use [compactMode] for inspector/continuous scan mode (less height, smaller photo).
class StudentIdCard extends StatelessWidget {
  final ScanResult result;
  final bool compactMode;

  const StudentIdCard({super.key, required this.result, this.compactMode = false});

  String? _fullPhotoUrl() {
    final url = result.studentPhotoUrl;
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final base = IdCardApi.baseUrl.replaceAll(RegExp(r'/$'), '');
    return '$base${url.startsWith('/') ? url : '/$url'}';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 360 || size.height < 600;
    final photoSize = compactMode
        ? 56.0
        : (size.width > 600 ? 100.0 : (isSmall ? 80.0 : 88.0));
    final maxCardWidth = size.width > 600 ? 500.0 : size.width - 48;
    final useCompactLayout = compactMode;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.95, end: 1.0),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Transform.scale(
        scale: value,
        child: child,
      ),
      child: Container(
        constraints: BoxConstraints(maxWidth: maxCardWidth),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radius20),
          boxShadow: AppTheme.cardShadow,
          color: AppTheme.surface,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radius20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  AppTheme.neutralBg.withValues(alpha: 0.3),
                ],
              ),
            ),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Gradient header: school name + status badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: useCompactLayout ? AppTheme.space12 : AppTheme.space20,
                      vertical: useCompactLayout ? AppTheme.space8 : AppTheme.space12,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardHeaderGradient,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            result.schoolName ?? 'Estudiante',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: useCompactLayout ? 13 : 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _StatusBadge(disciplineCount: result.disciplineCount),
                      ],
                    ),
                  ),

                  // Main content
                  Padding(
                    padding: EdgeInsets.all(useCompactLayout ? AppTheme.space12 : AppTheme.space20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StudentPhoto(
                          photoUrl: _fullPhotoUrl(),
                          size: photoSize,
                        ),
                        SizedBox(width: useCompactLayout ? AppTheme.space8 : AppTheme.space16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                result.studentName,
                                style: AppTheme.titleMedium.copyWith(
                                  fontSize: useCompactLayout ? 16 : (isSmall ? 20 : 24),
                                  color: Colors.grey.shade900,
                                  height: 1.2,
                                ),
                                maxLines: useCompactLayout ? 1 : 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (!useCompactLayout) const SizedBox(height: AppTheme.space8),
                              if (useCompactLayout) const SizedBox(height: AppTheme.space4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.school,
                                    size: useCompactLayout ? 14 : 18,
                                    color: AppTheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${result.grade} - ${result.group}',
                                      style: AppTheme.bodyMedium.copyWith(
                                        fontSize: useCompactLayout ? 12 : 14,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: useCompactLayout ? 6 : 8),
                              _InfoLine(
                                icon: Icons.schedule,
                                label: 'Jornada',
                                value: (result.shiftName != null && result.shiftName!.trim().isNotEmpty)
                                    ? result.shiftName!.trim()
                                    : '—',
                                compact: useCompactLayout,
                              ),
                              SizedBox(height: useCompactLayout ? 4 : 6),
                              _InfoLine(
                                icon: Icons.support_agent,
                                label: 'Consejero',
                                value: (result.counselorName != null && result.counselorName!.trim().isNotEmpty)
                                    ? result.counselorName!.trim()
                                    : '—',
                                compact: useCompactLayout,
                              ),
                              SizedBox(height: useCompactLayout ? 4 : 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: useCompactLayout ? 14 : 18,
                                    color: AppTheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Cuenta',
                                          style: AppTheme.caption.copyWith(
                                            fontSize: useCompactLayout ? 10 : 11,
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: useCompactLayout ? 6 : 8,
                                            vertical: useCompactLayout ? 2 : 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: result.isStudentAccountActive
                                                ? const Color(0xFFDCFCE7)
                                                : const Color(0xFFFEE2E2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            result.isStudentAccountActive ? 'Activo' : 'Inactivo',
                                            style: GoogleFonts.inter(
                                              fontSize: useCompactLayout ? 11 : 12,
                                              fontWeight: FontWeight.w800,
                                              color: result.isStudentAccountActive
                                                  ? const Color(0xFF166534)
                                                  : const Color(0xFF991B1B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (!useCompactLayout &&
                                  result.studentCode != null &&
                                  result.studentCode!.isNotEmpty) ...[
                                const SizedBox(height: AppTheme.space4),
                                Text(
                                  result.studentCode!,
                                  style: AppTheme.caption.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool compact;

  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: compact ? 14 : 18, color: AppTheme.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTheme.caption.copyWith(
                  fontSize: compact ? 10 : 11,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTheme.bodyMedium.copyWith(
                  fontSize: compact ? 11 : 13,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final int? disciplineCount;

  const _StatusBadge({this.disciplineCount});

  @override
  Widget build(BuildContext context) {
    if (disciplineCount == null) return const SizedBox.shrink();
    final hasReports = disciplineCount! > 0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.9, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.elasticOut,
      builder: (context, value, child) => Transform.scale(scale: value, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.space12,
          vertical: AppTheme.space4,
        ),
        decoration: BoxDecoration(
          color: hasReports
              ? AppTheme.warning.withValues(alpha: 0.95)
              : AppTheme.success.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasReports ? Icons.warning_amber_rounded : Icons.check_circle,
              size: 16,
              color: hasReports
                  ? const Color(0xFF7D3C00)
                  : const Color(0xFF0B5E2E),
            ),
            const SizedBox(width: 4),
            Text(
              hasReports
                  ? '$disciplineCount'
                  : 'OK',
              style: GoogleFonts.inter(
                color: hasReports
                    ? const Color(0xFF7D3C00)
                    : const Color(0xFF0B5E2E),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentPhoto extends StatefulWidget {
  final String? photoUrl;
  final double size;

  const _StudentPhoto({required this.photoUrl, required this.size});

  @override
  State<_StudentPhoto> createState() => _StudentPhotoState();
}

class _StudentPhotoState extends State<_StudentPhoto> {
  @override
  Widget build(BuildContext context) {
    if (widget.photoUrl == null || widget.photoUrl!.isEmpty) {
      return _buildPlaceholder();
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: ClipOval(
          child: Image.network(
            widget.photoUrl!,
            fit: BoxFit.cover,
            width: widget.size,
            height: widget.size,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              return AnimatedOpacity(
                opacity: frame != null ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                child: child,
              );
            },
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: child,
      ),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primary.withValues(alpha: 0.15),
              AppTheme.primaryLight.withValues(alpha: 0.08),
            ],
          ),
          border: Border.all(
            color: AppTheme.primary.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.person,
          size: widget.size * 0.45,
          color: AppTheme.primary.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
