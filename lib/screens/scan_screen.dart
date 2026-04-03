import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';
import '../models/student_risk.dart';
import '../services/id_card_api.dart';
import '../theme/app_theme.dart';
import '../utils/storage.dart';
import 'inspector_dashboard_screen.dart';
import 'login_screen.dart';
import 'result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with TickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;
  bool _scanLocked = false;
  bool _continuousMode = false;
  int _scannedCount = 0;
  int _incidentsCount = 0;
  int _deniedCount = 0;
  final List<StudentRisk> _atRiskStudents = [];
  String? _lastScannedToken;
  DateTime? _lastScanTime;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _flashController;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  void _triggerFrameFlash() {
    _flashController.forward(from: 0);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _flashController.dispose();
    _controller.dispose();
    super.dispose();
  }

  static const _tokenDedupWindow = Duration(seconds: 2);

  Future<void> _handleScan(BarcodeCapture capture) async {
    if (_scanLocked || _isProcessing) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    final token = barcode.rawValue;
    if (token == null || token.isEmpty) return;

    // Token deduplication: ignore same QR within 2s window
    final now = DateTime.now();
    if (_lastScannedToken == token && _lastScanTime != null &&
        now.difference(_lastScanTime!) < _tokenDedupWindow) {
      return;
    }
    _lastScannedToken = token;
    _lastScanTime = now;

    setState(() {
      _isProcessing = true;
      _scanLocked = true;
    });
    HapticFeedback.mediumImpact();
    _triggerFrameFlash();

    // Vibración al detectar QR
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 100);
    }

    try {
      final jwt = await Storage.getToken();
      if (jwt == null || jwt.isEmpty) {
        if (mounted) {
          setState(() {
            _isProcessing = false;
            _scanLocked = false;
          });
          _showError('No hay sesión activa. Por favor inicie sesión.');
        }
        return;
      }

      final result = await IdCardApi.scan(token, jwt);

      if (mounted) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => ResultScreen(
              result: result,
              continuousMode: _continuousMode,
            ),
            fullscreenDialog: true,
            transitionDuration: const Duration(milliseconds: 250),
            reverseTransitionDuration: const Duration(milliseconds: 250),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                child: FadeTransition(
                opacity: animation,
                  child: child,
                ),
              );
            },
          ),
        ).then((_) async {
          if (!mounted) return;
          setState(() => _isProcessing = false);
          _scannedCount++;
          if ((result.disciplineCount ?? 0) > 0) {
            _incidentsCount++;
          }
          if (!result.allowed) {
            _deniedCount++;
          }
          // Acumular estudiantes en riesgo (3+ incidentes)
          final count = result.disciplineCount ?? 0;
          if (count >= 3 && result.studentId != null) {
            final risk = StudentRisk(
              studentId: result.studentId!,
              studentName: result.studentName,
              grade: result.grade,
              group: result.group,
              incidentCount: count,
              lastIncidentDate: DateTime.now(),
              riskLevel: StudentRisk.evaluateRisk(count),
              photoUrl: result.studentPhotoUrl,
            );
            setState(() {
              _atRiskStudents.removeWhere((s) => s.studentId == result.studentId);
              _atRiskStudents.insert(0, risk);
              _atRiskStudents.sort((a, b) => b.incidentCount.compareTo(a.incidentCount));
            });
          }
          await Future.delayed(const Duration(milliseconds: 800));
          if (mounted) {
            setState(() => _scanLocked = false);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _scanLocked = false;
        });
        _showError('Error: ${e.toString()}');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Escáner de pantalla completa
          MobileScanner(
            controller: _controller,
            fit: BoxFit.cover,
            onDetect: _handleScan,
          ),

          // Overlay oscuro semi-transparente con área de escaneo resaltada
          CustomPaint(
            painter: _ScannerOverlayPainter(
              scanAreaSize: 280,
              overlayColor: Colors.black.withValues(alpha: 0.6),
            ),
            child: const SizedBox.expand(),
          ),

          // Overlay superior: modo inspector + instrucciones
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Modo inspector toggle
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Expanded(
                            child: Text(
                              'Modo inspector (escaneo continuo)',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.95),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Switch(
                            value: _continuousMode,
                            onChanged: (v) => setState(() => _continuousMode = v),
                            activeTrackColor: AppTheme.primary.withValues(alpha: 0.5),
                            activeThumbColor: AppTheme.primary,
                          ),
                        ],
                      ),
                    ),
                    if (_continuousMode) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.space16,
                          vertical: AppTheme.space8,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppTheme.elevatedShadow(6),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield, color: Colors.white, size: 20),
                                const SizedBox(width: AppTheme.space8),
                                Text(
                                  'Modo inspector activo',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tras cada carnet: use «Ver detalle» o «Siguiente carnet».',
                              style: GoogleFonts.inter(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: 11,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: const Text(
                        'Escanee el carnet del estudiante',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Marco visual animado para guiar el escaneo
          Center(child: _buildScanFrame()),

          // Línea láser animada (efecto escáner)
          Center(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, -140 + (_pulseController.value * 280)),
                      child: Container(
                        width: 280,
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppTheme.success,
                              Colors.transparent,
                            ],
                          ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.success.withValues(alpha: 0.8),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Feedback inmediato al detectar escaneo
          if (_isProcessing)
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: 1,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.75),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            strokeWidth: 3,
                          ),
                        ),
                        const SizedBox(height: AppTheme.space16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.space20,
                            vertical: AppTheme.space12,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(AppTheme.radius16),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.qr_code_scanner, color: Colors.white, size: 22),
                              const SizedBox(width: AppTheme.space12),
                              Text(
                                'Procesando...',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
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
            ),

          // Floating Inspector Panel (top-right when continuous) or bottom stats
          if (_continuousMode && (_scannedCount > 0 || _incidentsCount > 0 || _deniedCount > 0))
            Positioned(
              top: AppTheme.space16,
              right: AppTheme.space16,
              child: SafeArea(
                bottom: false,
                child: _OperationalStatsPanel(
                  scannedCount: _scannedCount,
                  incidentsCount: _incidentsCount,
                  deniedCount: _deniedCount,
                ),
              ),
            ),
          if (!_continuousMode && (_scannedCount > 0 || _incidentsCount > 0 || _deniedCount > 0))
            Positioned(
              left: 0,
              right: 0,
              bottom: 80,
              child: SafeArea(
                top: false,
                child: Center(
                  child: _OperationalStatsPanel(
                    scannedCount: _scannedCount,
                    incidentsCount: _incidentsCount,
                    deniedCount: _deniedCount,
                  ),
                ),
              ),
            ),

          // Botones de acción
          SafeArea(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Botón de logout
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        final navigator = Navigator.of(context);
                        Storage.saveToken("").then((_) {
                          if (mounted) {
                            navigator.pushReplacement(
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        child: const Icon(Icons.logout, color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                ),
                // Botón de dashboard
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InspectorDashboardScreen(
                              scannedCount: _scannedCount,
                              incidentsCount: _incidentsCount,
                              deniedCount: _deniedCount,
                              atRiskStudents: _atRiskStudents,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        child: const Icon(Icons.dashboard, color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                ),
                // Botón de flash
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _controller.toggleTorch();
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        child: const Icon(Icons.flash_on, color: Colors.white, size: 32),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanFrame() {
    return Center(
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseAnimation, _flashController]),
        builder: (context, child) {
          final flashT = _flashController.value;
          final flashIntensity = flashT <= 0.5
              ? Curves.easeOut.transform(flashT * 2)
              : Curves.easeIn.transform((1 - flashT) * 2);
          final frameColor = Color.lerp(Colors.white, AppTheme.primary, flashIntensity) ?? Colors.white;
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: frameColor, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: frameColor.withValues(alpha: 0.3),
                    blurRadius: flashIntensity > 0.5 ? 24 : 20,
                    spreadRadius: flashIntensity > 0.5 ? 4 : 2,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  _buildCorner(Alignment.topLeft),
                  _buildCorner(Alignment.topRight),
                  _buildCorner(Alignment.bottomLeft),
                  _buildCorner(Alignment.bottomRight),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCorner(Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          border: Border(
            top: alignment == Alignment.topLeft || alignment == Alignment.topRight
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
            bottom: alignment == Alignment.bottomLeft || alignment == Alignment.bottomRight
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
            left: alignment == Alignment.topLeft || alignment == Alignment.bottomLeft
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
            right: alignment == Alignment.topRight || alignment == Alignment.bottomRight
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: alignment == Alignment.topLeft ? const Radius.circular(20) : Radius.zero,
            topRight: alignment == Alignment.topRight ? const Radius.circular(20) : Radius.zero,
            bottomLeft: alignment == Alignment.bottomLeft ? const Radius.circular(20) : Radius.zero,
            bottomRight: alignment == Alignment.bottomRight ? const Radius.circular(20) : Radius.zero,
          ),
        ),
      ),
    );
  }
}

class _OperationalStatsPanel extends StatelessWidget {
  final int scannedCount;
  final int incidentsCount;
  final int deniedCount;

  const _OperationalStatsPanel({
    required this.scannedCount,
    required this.incidentsCount,
    required this.deniedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space16,
        vertical: AppTheme.space12,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppTheme.radius16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: AppTheme.elevatedShadow(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatCard(
            icon: Icons.person,
            value: scannedCount,
            label: 'Escaneados',
            color: AppTheme.success,
          ),
          const SizedBox(width: AppTheme.space20),
          _StatCard(
            icon: Icons.warning_amber_rounded,
            value: incidentsCount,
            label: 'Incidentes',
            color: AppTheme.warning,
          ),
          const SizedBox(width: AppTheme.space20),
          _StatCard(
            icon: Icons.block,
            value: deniedCount,
            label: 'Denegados',
            color: AppTheme.danger,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('$label$value'),
      tween: Tween(begin: 0.9, end: 1.0),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final double scanAreaSize;
  final Color overlayColor;

  _ScannerOverlayPainter({required this.scanAreaSize, required this.overlayColor});

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final hole = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: scanAreaSize,
          height: scanAreaSize,
        ),
        const Radius.circular(20),
      ));
    final mask = Path.combine(PathOperation.difference, fullRect, hole);
    canvas.drawPath(mask, Paint()..color = overlayColor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
