import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SplashCandle extends StatefulWidget {
  const SplashCandle({super.key});

  @override
  State<SplashCandle> createState() => _SplashCandleState();
}

class _SplashCandleState extends State<SplashCandle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flameScale;
  late Animation<double> _flameOpacity;
  bool _isLit = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _flameScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _flameOpacity = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _lightCandle();
  }

  Future<void> _lightCandle() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _isLit = true);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 100,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Candle body
          Container(
            width: 20,
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.parchment.withOpacity(0.8),
                  AppColors.wood,
                ],
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Wick
          Positioned(
            bottom: 70,
            child: Container(
              width: 3,
              height: 8,
              color: Colors.black54,
            ),
          ),
          // Flame
          if (_isLit)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: _flameScale.value,
                  child: Opacity(
                    opacity: _flameOpacity.value *
                        (0.8 + 0.2 * ((DateTime.now().millisecond % 100) / 100)),
                    child: CustomPaint(
                      size: const Size(20, 30),
                      painter: FlamePainter(),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class FlamePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: Alignment.bottomCenter,
        radius: 1.0,
        colors: [
          Colors.yellow[200]!,
          Colors.orange[300]!,
          Colors.orange[700]!.withOpacity(0.5),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.5,
        size.width,
        size.height * 0.9,
      )
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.85,
        0,
        size.height * 0.9,
      )
      ..quadraticBezierTo(
        size.width * 0.2,
        size.height * 0.5,
        size.width / 2,
        0,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
