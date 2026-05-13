import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _flashOn = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const scanSize = 240.0;
    final scanTop = size.height * 0.28;
    final scanLeft = (size.width - scanSize) / 2;
    final scanRect = Rect.fromLTWH(scanLeft, scanTop, scanSize, scanSize);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Simulated camera background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.1),
                  radius: 0.9,
                  colors: [Color(0xFF1C1C1C), Colors.black],
                ),
              ),
            ),
          ),
          // Dark overlay with punch-out
          Positioned.fill(
            child: CustomPaint(
              painter: _QrOverlayPainter(scanRect: scanRect),
            ),
          ),
          // Corner markers
          Positioned(
            top: scanTop,
            left: scanLeft,
            child: const _Corner(),
          ),
          Positioned(
            top: scanTop,
            left: scanLeft + scanSize - 28,
            child: const _Corner(flipH: true),
          ),
          Positioned(
            top: scanTop + scanSize - 28,
            left: scanLeft,
            child: const _Corner(flipV: true),
          ),
          Positioned(
            top: scanTop + scanSize - 28,
            left: scanLeft + scanSize - 28,
            child: const _Corner(flipH: true, flipV: true),
          ),
          // Scan line
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, child) => Positioned(
              top: scanTop + 8 + _ctrl.value * (scanSize - 16),
              left: scanLeft + 16,
              right: size.width - scanLeft - scanSize + 16,
              child: const _ScanLine(),
            ),
          ),
          // Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: _GlassButton(
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  Text(
                    'Scan and Pay',
                    style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _flashOn = !_flashOn),
                        child: _GlassButton(
                          active: _flashOn,
                          child: Icon(
                            _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                            color: _flashOn ? AppColors.accentPrimary : Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _GlassButton(
                        child: const Icon(
                          Icons.flip_camera_ios_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Hint text below viewfinder
          Positioned(
            top: scanTop + scanSize + 24,
            left: 0,
            right: 0,
            child: Text(
              'Наведите камеру на QR-код\nдля автоматического распознавания',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white60),
              textAlign: TextAlign.center,
            ),
          ),
          // Bottom buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  children: [
                    _UploadButton(onTap: () {}),
                    const SizedBox(height: 12),
                    Text(
                      'Или введите сумму вручную',
                      style: AppTextStyles.labelSmall.copyWith(color: Colors.white38),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Overlay painter ───────────────────────────────────────────────────────────

class _QrOverlayPainter extends CustomPainter {
  const _QrOverlayPainter({required this.scanRect});
  final Rect scanRect;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(4)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: 0.75));
  }

  @override
  bool shouldRepaint(_QrOverlayPainter old) => old.scanRect != scanRect;
}

// ── Corner marker ─────────────────────────────────────────────────────────────

class _Corner extends StatelessWidget {
  const _Corner({this.flipH = false, this.flipV = false});
  final bool flipH;
  final bool flipV;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flipH ? -1 : 1,
      scaleY: flipV ? -1 : 1,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Stack(
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.accentPrimary,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPrimary.withValues(alpha: 0.8),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            Container(
              width: 4,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.accentPrimary,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPrimary.withValues(alpha: 0.8),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Scan line ─────────────────────────────────────────────────────────────────

class _ScanLine extends StatelessWidget {
  const _ScanLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accentPrimary.withValues(alpha: 0),
            AppColors.accentPrimary,
            AppColors.accentPrimary.withValues(alpha: 0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPrimary.withValues(alpha: 0.8),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

// ── Glass button ──────────────────────────────────────────────────────────────

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.child, this.active = false});
  final Widget child;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: active
                ? AppColors.accentPrimary.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active
                  ? AppColors.accentPrimary.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.15),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Upload button ─────────────────────────────────────────────────────────────

class _UploadButton extends StatefulWidget {
  const _UploadButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_UploadButton> createState() => _UploadButtonState();
}

class _UploadButtonState extends State<_UploadButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo_library_outlined, color: Colors.white, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    'Загрузить из галереи',
                    style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
