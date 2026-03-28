import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import 'login_screen.dart';
import '../core/main_scaffold.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale, _slideUp;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    _fade    = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.5, curve: Curves.easeOut)));
    _scale   = Tween<double>(begin: 0.6, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.6, curve: Curves.elasticOut)));
    _slideUp = Tween<double>(begin: 30, end: 0).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 0.8, curve: Curves.easeOut)));
    _ctrl.forward();
    _navigate();
  }

  void _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;
    final provider = context.read<AppProvider>();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => provider.isLoggedIn ? const MainScaffold() : const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2A7A6F), Color(0xFF1B5C52), Color(0xFF153F39)],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // Decorative circles
          Positioned(top: -80, right: -60,
              child: Container(width: 250, height: 250,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.05)))),
          Positioned(bottom: -100, left: -80,
              child: Container(width: 300, height: 300,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04)))),
          Positioned(top: size.height * 0.3, left: -40,
              child: Container(width: 160, height: 160,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.03)))),

          // Content
          SafeArea(
            child: Center(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(
                        scale: _scale,
                        child: Container(
                          width: 130, height: 130,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
                          ),
                          child: const Center(
                            child: Text('🏛️', style: TextStyle(fontSize: 66)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // App name + tagline
                    FadeTransition(
                      opacity: _fade,
                      child: Transform.translate(
                        offset: Offset(0, _slideUp.value),
                        child: Column(children: [
                          // GeshtAR — brand name
                          RichText(
                            text: const TextSpan(children: [
                              TextSpan(text: 'Gesht',
                                  style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 48,
                                      fontWeight: FontWeight.w700, color: Colors.white)),
                              TextSpan(text: 'AR',
                                  style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 48,
                                      fontWeight: FontWeight.w700, color: Color(0xFFFBC55A))),
                            ]),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'AR Educational Packages\nfor School Trips',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16, color: Colors.white.withOpacity(0.78),
                              height: 1.55, fontWeight: FontWeight.w400,
                            ),
                          ),
                        ]),
                      ),
                    ),

                    const SizedBox(height: 80),

                    // Loading indicator
                    FadeTransition(
                      opacity: _fade,
                      child: Column(children: [
                        SizedBox(
                          width: 36, height: 36,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading your experience...',
                          style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5)),
                        ),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom credit
          Positioned(
            bottom: 32, left: 0, right: 0,
            child: FadeTransition(
              opacity: _fade,
              child: Text(
                'University of Kurdistan Hewlêr',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
