import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'splash_candle.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bookOpacity;
  late Animation<double> _titleOpacity;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _bookScale;

  bool _showBook = false;
  bool _showTitle = false;
  bool _showSubtitle = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _bookOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _bookScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    setState(() => _showBook = true);
    _controller.forward();

    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _showTitle = true);

    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _showSubtitle = true);

    await Future.delayed(const Duration(milliseconds: 400));
    widget.onComplete();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SplashCandle(),
            const SizedBox(height: 40),
            if (_showBook)
              FadeTransition(
                opacity: _bookOpacity,
                child: ScaleTransition(
                  scale: _bookScale,
                  child: Container(
                    width: 200,
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.wood,
                          AppColors.background,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.accent.withOpacity(0.5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Book pages effect
                        Positioned(
                          left: 10,
                          top: 10,
                          right: 10,
                          bottom: 10,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.parchment.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        // Decorative line
                        Positioned(
                          left: 20,
                          right: 20,
                          top: 30,
                          child: Container(
                            height: 1,
                            color: AppColors.accent.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 30),
            if (_showTitle)
              FadeTransition(
                opacity: _titleOpacity,
                child: const Text(
                  'Fantasy Kitchen',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: AppColors.parchment,
                    letterSpacing: 2,
                  ),
                ),
              ),
            if (_showSubtitle)
              FadeTransition(
                opacity: _subtitleOpacity,
                child: const Text(
                  'Домашний гримуар',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 18,
                    color: AppColors.accent,
                    letterSpacing: 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
