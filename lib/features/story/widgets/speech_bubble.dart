import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Visor speak bubble widget pointing left towards Pip.
class SpeechBubble extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const SpeechBubble({
    super.key,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Speech bubble card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(24),
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.12),
                width: 2,
              ),
            ),
            child: Text(
              text,
              style: AppTextStyles.bodyLarge.copyWith(height: 1.4),
            ),
          ),
          // Triangle pointing left
          Positioned(
            left: -10,
            top: 14,
            child: CustomPaint(
              painter: _TrianglePainter(
                borderColor: AppColors.primary.withValues(alpha: 0.12),
                fillColor: Colors.white,
              ),
              size: const Size(10, 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color borderColor;
  final Color fillColor;

  _TrianglePainter({required this.borderColor, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final Paint borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Path path = Path();
    path.moveTo(size.width, 0);
    path.lineTo(0, size.height / 2);
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, fillPaint);

    final Path borderPath = Path();
    borderPath.moveTo(size.width, 0);
    borderPath.lineTo(0, size.height / 2);
    borderPath.lineTo(size.width, size.height);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
