import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/services/local_storage.dart';

/// Splash screen with animated AI theme
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  String _displayText = '';
  final String _fullText = 'Initializing CommuteIQ...';
  int _textIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTypewriterEffect();
    _navigateAfterDelay();
  }

  void _startTypewriterEffect() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;

      if (_textIndex < _fullText.length) {
        setState(() {
          _displayText = _fullText.substring(0, _textIndex + 1);
          _textIndex++;
        });
        _startTypewriterEffect();
      }
    });
  }

  Future<void> _navigateAfterDelay() async {
    await Future<void>.delayed(AppConstants.splashDuration);

    if (!mounted) return;

    final localStorage = getIt<LocalStorage>();

    // Reset AI usage if new day
    await localStorage.resetAiUsageIfNewDay();

    // Check if widget is still mounted before navigation
    if (!mounted) return;

    // Navigate based on onboarding status
    if (localStorage.isOnboardingComplete()) {
      context.go(Routes.dashboard);
    } else {
      context.go(Routes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [AppColors.backgroundDark, const Color(0xFF1A1A2E)]
                : [AppColors.primaryLight, const Color(0xFF0077B6)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Brain/Network Icon
                _buildAnimatedIcon(),

                const SizedBox(height: 40),

                // App Name
                const Text(
                  'CommuteIQ',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0),

                const SizedBox(height: 8),

                // Tagline
                Text(
                  'AI Commute Cost Saver',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.8),
                    letterSpacing: 1,
                  ),
                ).animate(delay: 300.ms).fadeIn(duration: 600.ms),

                const SizedBox(height: 60),

                // Typewriter Text
                Text(
                  _displayText,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.7),
                    fontFamily: 'monospace',
                  ),
                ),

                const SizedBox(height: 24),

                // Loading indicator
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ).animate(delay: 500.ms).fadeIn(duration: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon() {
    // Try to load Lottie animation first, fallback to custom animation
    try {
      return SizedBox(
        width: 120,
        height: 120,
        child: Lottie.asset(
          'assets/animations/splash_animation.json',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to custom animation if Lottie file not found
            return _buildCustomAnimation();
          },
        ),
      );
    } catch (e) {
      return _buildCustomAnimation();
    }
  }

  Widget _buildCustomAnimation() {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
          ).animate(onPlay: (c) => c.repeat()).rotate(duration: 3.seconds),

          // Middle ring
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
              begin: const Offset(1, 1),
              end: const Offset(1.1, 1.1),
              duration: 1.5.seconds,),

          // Inner icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.route,
              color: Colors.white,
              size: 32,
            ),
          )
              .animate()
              .fadeIn(duration: 800.ms)
              .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1)),

          // Neural dots
          ..._buildNeuralDots(),
        ],
      ),
    );
  }

  List<Widget> _buildNeuralDots() {
    final dots = <Widget>[];
    final positions = [
      const Offset(0, -50),
      const Offset(43, -25),
      const Offset(43, 25),
      const Offset(0, 50),
      const Offset(-43, 25),
      const Offset(-43, -25),
    ];

    for (var i = 0; i < positions.length; i++) {
      dots.add(
        Positioned(
          left: 60 + positions[i].dx - 4,
          top: 60 + positions[i].dy - 4,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          )
              .animate(
                  delay: (100 * i).ms, onPlay: (c) => c.repeat(reverse: true),)
              .fadeIn(duration: 500.ms)
              .then()
              .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.3, 1.3),
                  duration: 800.ms,),
        ),
      );
    }

    return dots;
  }
}
