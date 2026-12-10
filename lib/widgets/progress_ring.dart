// progress_ring.dart
// دائرة نسبة الإنجاز البيضاء (تتحرك بنعومة عند التغيير)

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/arabic.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 74,
    this.lineWidth = 8,
    this.fontSize = 17,
  });

  final double progress;
  final double size;
  final double lineWidth;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(value.clamp(0.0, 1.0), lineWidth),
            child: Center(
              child: Text(
                arabicPercent(progress),
                style: AppTheme.font(fontSize, weight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.lineWidth);

  final double progress;
  final double lineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final deflated = rect.deflate(lineWidth / 2);

    final track = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth;
    canvas.drawCircle(rect.center, deflated.width / 2, track);

    if (progress <= 0) return;
    final arc = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = lineWidth;
    canvas.drawArc(deflated, -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
