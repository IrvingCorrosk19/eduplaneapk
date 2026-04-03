import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';
import 'package:confetti/confetti.dart';
import '../models/scan_result.dart';
import '../models/quick_discipline_action.dart';
import '../models/student_risk.dart';
import '../theme/app_theme.dart';
import '../widgets/quick_incident_dialog.dart';
import '../widgets/risk_alert_card.dart';
import '../widgets/scale_on_tap.dart';
import '../widgets/student_id_card.dart';
import 'discipline_history_screen.dart';
import 'scan_student_detail_screen.dart';

class ResultScreen extends StatefulWidget {
  final ScanResult result;
  final bool continuousMode;

  const ResultScreen({super.key, required this.result, this.continuousMode = false});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late ConfettiController _confettiController;
  late AnimationController _successCircleController;
  late Animation<double> _successCircleScale;
  late AnimationController _disciplineAlertController;
  late Animation<double> _disciplineAlertFade;
  late Animation<Offset> _disciplineAlertSlide;
  late AnimationController _cardEntranceController;
  late Animation<double> _cardEntranceFade;
  late Animation<Offset> _cardEntranceSlide;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _disciplinePulseController;
  int _countdown = 2;
  bool _countdownCancelled = false;
  late int _totalMs;

  int _getCountdownMs() {
    if (widget.continuousMode) {
      // Modo inspector: no cerrar solo; el usuario elige "Ver detalle" o "Siguiente carnet".
      return 0;
    }
    return 2000;
  }

  @override
  void initState() {
    super.initState();
    _totalMs = _getCountdownMs();
    _countdown = (_totalMs / 1000.0).round();
    _setupAnimations();
    _vibrateForResult();
    _startCountdown();
  }

  void _setupAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _confettiController = ConfettiController(duration: const Duration(seconds: 3));

    // Success circle: 0.9 → 1.05 (0–0.2s), then 1.05 → 1.0 (0.2–0.35s)
    _successCircleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _successCircleScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.9, end: 1.05)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 200 / 350,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.05, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 150 / 350,
      ),
    ]).animate(_successCircleController);

    // Discipline alert: slide from bottom + fade (250ms)
    _disciplineAlertController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _disciplineAlertFade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _disciplineAlertController, curve: Curves.easeOut));
    _disciplineAlertSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _disciplineAlertController, curve: Curves.easeOut));

    _cardEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _cardEntranceFade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _cardEntranceController, curve: Curves.easeOut));
    _cardEntranceSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardEntranceController, curve: Curves.easeOutCubic));

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));

    _disciplinePulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _controller.forward();
    if (widget.result.allowed) {
      _confettiController.play();
      _successCircleController.forward();
      _cardEntranceController.forward();
    } else {
      _shakeController.forward();
    }
    if (widget.result.disciplineCount != null && widget.result.disciplineCount! > 0) {
      _disciplineAlertController.forward();
      _disciplinePulseController.repeat(reverse: true);
    }
  }

  void _startCountdown() {
    if (_totalMs <= 0) return;
    Future.delayed(Duration(milliseconds: _totalMs), () {
      if (!mounted || _countdownCancelled) return;
      Navigator.pop(context);
    });
    void tick(int elapsedMs) {
      if (elapsedMs >= _totalMs || !mounted || _countdownCancelled) return;
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted || _countdownCancelled) return;
        setState(() => _countdown = (_countdown - 1).clamp(0, 99));
        tick(elapsedMs + 1000);
      });
    }
    tick(0);
  }

  void _navigateToDiscipline() {
    _countdownCancelled = true;
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => DisciplineHistoryScreen(
          studentId: widget.result.studentId!,
          studentName: widget.result.studentName,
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
    ).then((_) {
      if (mounted && !widget.continuousMode) Navigator.pop(context);
    });
  }

  void _openDetailFull() {
    _countdownCancelled = true;
    HapticFeedback.mediumImpact();
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ScanStudentDetailScreen(result: widget.result),
      ),
    );
  }

  void _nextCarnet() {
    _countdownCancelled = true;
    HapticFeedback.mediumImpact();
    Navigator.pop(context);
  }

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

  void _showQuickIncidentDialog(String label, List<String> disciplineActions) {
    _countdownCancelled = true;
    HapticFeedback.mediumImpact();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => QuickIncidentDialog(
        studentId: widget.result.studentId!,
        studentName: widget.result.studentName,
        label: label,
        disciplineActions: disciplineActions,
        onSuccess: () {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Incidente registrado'),
              backgroundColor: Colors.green.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 250),
              reverseTransitionDuration: const Duration(milliseconds: 250),
              pageBuilder: (_, __, ___) =>
                  DisciplineHistoryScreen(
                studentId: widget.result.studentId!,
                studentName: widget.result.studentName,
              ),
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
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  Future<void> _vibrateForResult() async {
    // Sonido de feedback (opcional)
    if (widget.result.allowed) {
      SystemSound.play(SystemSoundType.click);
    } else {
      SystemSound.play(SystemSoundType.alert);
    }

    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      if (widget.result.allowed) {
        Vibration.vibrate(duration: 200);
        HapticFeedback.mediumImpact();
      } else {
        Vibration.vibrate(pattern: [0, 200, 100, 200]);
        HapticFeedback.heavyImpact();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    _successCircleController.dispose();
    _disciplineAlertController.dispose();
    _cardEntranceController.dispose();
    _shakeController.dispose();
    _disciplinePulseController.dispose();
    super.dispose();
  }

  Widget _statusIcon(IconData icon) {
    final compact = widget.continuousMode;
    return Container(
      padding: EdgeInsets.all(compact ? AppTheme.space16 : AppTheme.space24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.4),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: compact ? 64 : 100, color: Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAllowed = widget.result.allowed;
    final icon = isAllowed ? Icons.check_circle : Icons.cancel;
    final maxWidth = MediaQuery.sizeOf(context).width > 600 ? 500.0 : null;

    return Scaffold(
      backgroundColor: isAllowed ? AppTheme.success : AppTheme.danger,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isAllowed
                ? [AppTheme.success, AppTheme.successDark]
                : [AppTheme.danger, AppTheme.dangerDark],
          ),
        ),
        child: Stack(
          children: [
            if (isAllowed && !widget.continuousMode)
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirection: 3.14 / 2,
                  maxBlastForce: 5,
                  minBlastForce: 2,
                  emissionFrequency: 0.05,
                  numberOfParticles: 50,
                  gravity: 0.1,
                  colors: const [
                    Colors.white,
                    Colors.yellow,
                    AppTheme.primaryLight,
                    AppTheme.success,
                  ],
                ),
              ),

            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.space24,
                    vertical: AppTheme.space16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: maxWidth != null
                          ? BoxConstraints(maxWidth: maxWidth)
                          : const BoxConstraints(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Top status panel — large icon
                          isAllowed
                              ? ScaleTransition(
                                  scale: _successCircleScale,
                                  child: _statusIcon(icon),
                                )
                              : AnimatedBuilder(
                                  animation: _shakeController,
                                  builder: (context, child) {
                                    final t = _shakeAnimation.value;
                                    final shakeX = t < 1
                                        ? 12 * (1 - t) *
                                            (t < 0.25 ? 1 : (t < 0.5 ? -1 : (t < 0.75 ? 1 : -0.5)))
                                        : 0.0;
                                    return Transform.translate(
                                      offset: Offset(shakeX, 0),
                                      child: ScaleTransition(
                                        scale: _scaleAnimation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: _statusIcon(icon),
                                ),
                          const SizedBox(height: AppTheme.space24),

                          // Status message
                          ScaleTransition(
                            scale: _scaleAnimation,
                            child: Text(
                              isAllowed ? 'ACCESS GRANTED' : 'ACCESS DENIED',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: widget.continuousMode ? 22 : 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          if (widget.result.message.isNotEmpty) ...[
                            const SizedBox(height: AppTheme.space8),
                            Text(
                              widget.result.message,
                              style: GoogleFonts.inter(
                                color: Colors.white.withValues(alpha: 0.95),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                      
                      // Información del estudiante (solo si está permitido)
                      if (widget.result.allowed) ...[
                        SizedBox(height: widget.continuousMode ? 16 : 32),
                        // Tarjeta digital del estudiante
                        FadeTransition(
                          opacity: _cardEntranceFade,
                          child: SlideTransition(
                            position: _cardEntranceSlide,
                            child: StudentIdCard(
                              result: widget.result,
                              compactMode: widget.continuousMode,
                            ),
                          ),
                        ),
                        SizedBox(height: widget.continuousMode ? 12 : 20),
                        // Alerta disciplinaria unificada:
                        // count >= 3 → solo _RiskAlertCard (nivel warning/high)
                        // count 1-2  → solo caja naranja ATENCIÓN
                        if (() {
                          final count = widget.result.disciplineCount ?? 0;
                          return count >= 3;
                        }())
                          FadeTransition(
                            opacity: _cardEntranceFade,
                            child: SlideTransition(
                              position: _cardEntranceSlide,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: AppTheme.space16),
                                child: RiskAlertCard(
                                  riskLevel: StudentRisk.evaluateRisk(widget.result.disciplineCount ?? 0),
                                  incidentCount: widget.result.disciplineCount ?? 0,
                                  compact: widget.continuousMode,
                                ),
                              ),
                            ),
                          ),
                        if (widget.result.disciplineCount != null &&
                            widget.result.disciplineCount! > 0 &&
                            widget.result.disciplineCount! < 3)
                          FadeTransition(
                            opacity: _disciplineAlertFade,
                            child: SlideTransition(
                              position: _disciplineAlertSlide,
                              child: AnimatedBuilder(
                                animation: _disciplinePulseController,
                                builder: (context, child) {
                                  final pulse = 1.0 + 0.02 * _disciplinePulseController.value;
                                  return Transform.scale(
                                    scale: pulse,
                                    child: child,
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: AppTheme.space16),
                                  padding: const EdgeInsets.all(AppTheme.space16),
                                  decoration: BoxDecoration(
                                    color: AppTheme.warning,
                                    borderRadius: BorderRadius.circular(AppTheme.radius16),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.5),
                                      width: 2,
                                    ),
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
                                        child: const Icon(
                                          Icons.warning_amber_rounded,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: AppTheme.space16),
                                      Expanded(
                                        child: Text(
                                          'ATENCIÓN: ${widget.result.disciplineCount} reporte${widget.result.disciplineCount! > 1 ? 's' : ''} disciplinario${widget.result.disciplineCount! > 1 ? 's' : ''}',
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.continuousMode &&
                            widget.result.disciplineCount != null &&
                            widget.result.disciplineCount! > 0 &&
                            widget.result.studentId != null) ...[
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ScaleOnTap(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _countdownCancelled = true;
                                  _showQuickIncidentDialog('Registrar incidente', ['Otras acciones']);
                                },
                                icon: const Icon(Icons.add_circle_outline, size: 20),
                                label: const Text('Registrar incidente'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.warning,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (!widget.continuousMode &&
                            widget.result.disciplineCount != null &&
                            widget.result.disciplineCount == 0)
                          Container(
                            margin: const EdgeInsets.only(bottom: AppTheme.space16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.space20,
                              vertical: AppTheme.space12,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.successDark.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(AppTheme.radius16),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                              boxShadow: AppTheme.elevatedShadow(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle_outline, color: Colors.white, size: 24),
                                const SizedBox(width: AppTheme.space12),
                                Text(
                                  'Estudiante sin reportes disciplinarios',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                                if (widget.result.studentId != null && !widget.continuousMode) ...[
                          const SizedBox(height: AppTheme.space12),
                          Container(
                            padding: const EdgeInsets.all(AppTheme.space16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppTheme.radius12),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Acciones rápidas',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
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
                                        onTap: () => _showQuickIncidentDialog(
                                          a.label,
                                          a.disciplineActions,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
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
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (widget.result.studentId != null) ...[
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ScaleOnTap(
                              child: OutlinedButton.icon(
                                onPressed: _navigateToDiscipline,
                              icon: const Icon(Icons.assignment_outlined, size: 22),
                              label: const Text(
                                'Ver historial disciplinario',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white, width: 2),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                      
                          const SizedBox(height: AppTheme.space24),
                          if (widget.continuousMode && _totalMs <= 0) ...[
                            Text(
                              'Revise la información o abra el detalle completo (historial, incidentes).',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: AppTheme.space16),
                            SizedBox(
                              width: double.infinity,
                              child: ScaleOnTap(
                                child: ElevatedButton.icon(
                                  onPressed: _openDetailFull,
                                  icon: const Icon(Icons.open_in_full, size: 22),
                                  label: Text(
                                    'Ver detalle completo',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppTheme.primary,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    elevation: 6,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.space12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _nextCarnet,
                                icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                                label: Text(
                                  'Siguiente carnet',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.white, width: 2),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: AppTheme.space16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.space24,
                                vertical: AppTheme.space12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(AppTheme.radius20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.refresh, color: Colors.white70, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Regresando en $_countdown...',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ],
      ),
    ),
  );
  }
}
