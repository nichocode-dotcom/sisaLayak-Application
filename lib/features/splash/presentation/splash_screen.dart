import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/features/auth/presentation/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleOffset;
  late final Animation<double> _taglineOpacity;
  late final Animation<Offset> _taglineOffset;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _titleOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.30, 0.70, curve: Curves.easeOut),
    );
    _titleOffset = Tween<Offset>(begin: const Offset(0, 14), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.30, 0.72, curve: Curves.easeOutCubic),
          ),
        );

    _taglineOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.50, 0.90, curve: Curves.easeOut),
    );
    _taglineOffset = Tween<Offset>(begin: const Offset(0, 10), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.50, 0.92, curve: Curves.easeOutCubic),
          ),
        );

    _entranceController.forward().whenComplete(() {
      if (!mounted) return;
      _navigationTimer = Timer(const Duration(milliseconds: 700), _goToLogin);
    });
  }

  void _goToLogin() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _entranceController,
            builder: (context, _) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: reduceMotion ? 1 : _logoOpacity.value,
                      child: Transform.scale(
                        scale: reduceMotion ? 1 : _logoScale.value,
                        child: Image.asset(
                          'public/logo/main_logo.png',
                          width: 188,
                          height: 188,
                          fit: BoxFit.contain,
                          semanticLabel: 'Logo SisaLayak',
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Opacity(
                      opacity: reduceMotion ? 1 : _titleOpacity.value,
                      child: Transform.translate(
                        offset: reduceMotion ? Offset.zero : _titleOffset.value,
                        child: const Text(
                          'SisaLayak',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF1A2421),
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Opacity(
                      opacity: reduceMotion ? 1 : _taglineOpacity.value,
                      child: Transform.translate(
                        offset: reduceMotion
                            ? Offset.zero
                            : _taglineOffset.value,
                        child: const Text(
                          'Makanan baik, jangan sampai terbuang.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF46534F),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
