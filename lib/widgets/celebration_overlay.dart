// celebration_overlay.dart
// الاحتفال: قلوب ونجوم وردية تتطاير عند إنجاز كل مهام اليوم

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({super.key});

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _Piece {
  _Piece(Random r)
      : x = r.nextDouble(),
        size = 12 + r.nextDouble() * 14,
        delay = r.nextDouble() * 0.8,
        duration = 2.0 + r.nextDouble() * 1.2,
        spin = (r.nextDouble() * 400 - 200) * pi / 180,
        icon = const [
          Icons.favorite_rounded,
          Icons.auto_awesome,
          Icons.star_rounded,
          Icons.favorite_rounded,
        ][r.nextInt(4)],
        color = const [
          AppColors.deepPink,
          AppColors.accent,
          AppColors.lightPink,
          AppColors.lavender,
        ][r.nextInt(4)];

  final double x, size, delay, duration, spin;
  final IconData icon;
  final Color color;
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  static const _total = 4.0; // أطول مدة ممكنة بالثواني (تأخير + سقوط)

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4000),
  )..forward();

  final _pieces = List.generate(45, (_) => _Piece(Random()));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // لا يمنع الضغط على الشاشة
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final seconds = _controller.value * _total;
              final bannerT = Curves.elasticOut.transform((seconds / 0.8).clamp(0.0, 1.0));

              return Stack(
                children: [
                  for (final p in _pieces)
                    _buildPiece(p, seconds, box),
                  Center(
                    child: Transform.scale(
                      scale: 0.5 + 0.5 * bannerT,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.deepPink,
                          borderRadius: BorderRadius.circular(100),
                          boxShadow: AppTheme.glow(opacity: 0.4, blur: 32),
                        ),
                        child: Text(
                          'أنجزتِ كل مهام اليوم! 🎉',
                          style: AppTheme.font(20, weight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPiece(_Piece p, double seconds, BoxConstraints box) {
    final t = ((seconds - p.delay) / p.duration).clamp(0.0, 1.0);
    final eased = Curves.easeIn.transform(t);
    final y = -40 + (box.maxHeight + 80) * eased;
    return Positioned(
      left: p.x * box.maxWidth - p.size / 2,
      top: y,
      child: Transform.rotate(
        angle: p.spin * eased,
        child: Icon(p.icon, size: p.size, color: p.color),
      ),
    );
  }
}
