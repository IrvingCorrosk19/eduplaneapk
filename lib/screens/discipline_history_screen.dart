import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/discipline_report.dart';
import '../services/discipline_service.dart';
import '../theme/app_theme.dart';
import '../utils/storage.dart';
import 'create_discipline_report_screen.dart';
import '../widgets/scale_on_tap.dart';
import 'discipline_detail_screen.dart';

class DisciplineHistoryScreen extends StatefulWidget {
  final String studentId;
  final String studentName;

  const DisciplineHistoryScreen({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  @override
  State<DisciplineHistoryScreen> createState() => _DisciplineHistoryScreenState();
}

class _DisciplineHistoryScreenState extends State<DisciplineHistoryScreen>
    with TickerProviderStateMixin {
  List<DisciplineReport> _reports = [];
  bool _loading = true;
  String? _error;
  String? _teacherId;
  late AnimationController _listAppearController;
  late AnimationController _emptyFloatController;

  @override
  void initState() {
    super.initState();
    _listAppearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _emptyFloatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _loadTeacherId();
    _loadReports();
  }

  @override
  void dispose() {
    _listAppearController.dispose();
    _emptyFloatController.dispose();
    super.dispose();
  }

  Future<void> _loadTeacherId() async {
    final userId = await Storage.getUserIdFromToken();
    if (mounted) setState(() => _teacherId = userId);
  }

  Future<void> _loadReports() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    _listAppearController.reset();

    try {
      final jwt = await Storage.getToken();
      if (jwt == null || jwt.isEmpty) {
        setState(() {
          _loading = false;
          _error = 'No hay sesión activa. Inicie sesión.';
        });
        return;
      }

      final reports = await DisciplineService.getStudentDiscipline(
        widget.studentId,
        jwt,
      );

      if (mounted) {
        setState(() {
          _reports = reports;
          _loading = false;
          _error = null;
        });
        _listAppearController.forward();
      }
    } catch (e) {
      if (mounted) {
        String msg = e.toString().replaceFirst('Exception: ', '');
        if (msg.contains('SocketException') || msg.contains('Connection refused') || msg.contains('Failed host lookup')) {
          msg = 'Sin conexión. Verifique la red.';
        } else if (msg.contains('TimeoutException')) {
          msg = 'Tiempo de espera agotado. Revise la conexión.';
        }
        setState(() {
          _loading = false;
          _error = msg;
        });
      }
    }
  }

  void _openCreateReport() async {
    if (_teacherId == null || _teacherId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo identificar al usuario. Inicie sesión nuevamente.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final created = await Navigator.push<bool>(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => CreateDisciplineReportScreen(
          studentId: widget.studentId,
          studentName: widget.studentName,
          teacherId: _teacherId!,
        ),
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          ),
        ),
      ),
    );
    if (created == true && mounted) {
      _loadReports();
    }
  }

  IconData _iconForCategory(String category) {
    final c = category.toLowerCase();
    if (c.contains('rendimiento')) return Icons.trending_up;
    if (c.contains('asistencia')) return Icons.schedule;
    if (c.contains('respeto')) return Icons.gavel;
    if (c.contains('comportamiento')) return Icons.psychology;
    if (c.contains('trabajo')) return Icons.work_outline;
    return Icons.assignment_outlined;
  }

  Color _colorForStatus(String status) {
    final s = status.toLowerCase();
    if (s.contains('escalad')) return Colors.orange;
    if (s.contains('pendiente')) return Colors.amber;
    if (s.contains('resuelt')) return Colors.green;
    if (s.contains('revisión')) return Colors.blue;
    if (s.contains('en revisión')) return Colors.blue;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('Historial disciplinario'),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      floatingActionButton: !_loading && _teacherId != null && _teacherId!.isNotEmpty
          ? ScaleOnTap(
              child: FloatingActionButton.extended(
              onPressed: _openCreateReport,
              backgroundColor: AppTheme.primary,
              elevation: 4,
              icon: const Icon(Icons.add),
              label: const Text('Registrar incidente', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            )
          : null,
      body: _loading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Cargando...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : _error != null
              ? _buildErrorState()
              : _reports.isEmpty
                  ? _buildEmptyState()
                  : _buildReportList(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                _loadReports();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _emptyFloatController,
              builder: (context, child) {
                final dy = 4 * (2 * _emptyFloatController.value - 1);
                return Transform.translate(
                  offset: Offset(0, dy),
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_outline,
                  size: 72,
                  color: Colors.grey.shade400,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No hay reportes disciplinarios',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Este estudiante no tiene incidentes registrados',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            widget.studentName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadReports,
            color: AppTheme.primary,
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                _teacherId != null && _teacherId!.isNotEmpty ? 88 : 24,
              ),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                // Distribución proporcional: todos los items se reparten [0, 1.0]
                // independientemente de cuántos haya. Ventana = 40% de la duración.
                const window = 0.4;
                final normalizedPos = _reports.length > 1
                    ? index / (_reports.length - 1)
                    : 0.0;
                final start = (normalizedPos * (1.0 - window)).clamp(0.0, 1.0);
                final end = (start + window).clamp(0.0, 1.0);
                final staggered = CurvedAnimation(
                  parent: _listAppearController,
                  curve: Interval(start, end, curve: Curves.easeOut),
                );
                return FadeTransition(
                  opacity: staggered,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.03),
                      end: Offset.zero,
                    ).animate(staggered),
                    child: _buildReportCard(report),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard(DisciplineReport report) {
    final shortDesc = report.description.length > 80
        ? '${report.description.substring(0, 80)}...'
        : report.description;
    final statusColor = _colorForStatus(report.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => DisciplineDetailScreen(report: report),
              transitionDuration: const Duration(milliseconds: 250),
              reverseTransitionDuration: const Duration(milliseconds: 250),
              transitionsBuilder: (_, animation, __, child) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.05),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                  child: child,
                ),
              ),
            ),
          );
        },
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 5,
                color: statusColor,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _iconForCategory(report.category),
                          size: 24,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              report.category,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppTheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.person_outline, size: 14, color: Colors.grey.shade600),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    report.teacher,
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                                const SizedBox(width: 6),
                                Text(
                                  '${report.date} ${report.time}',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                            if (shortDesc.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                shortDesc,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      _buildStatusChip(report.status),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final chipColor = _colorForStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: chipColor.withValues(alpha: 0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: chipColor,
        ),
      ),
    );
  }
}
