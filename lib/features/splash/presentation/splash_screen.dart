import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_dashboard_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _navigationTimer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _navigationTimer = Timer(
      const Duration(milliseconds: 2200),
      _navigateToSignup,
    );
  }

  Future<void> _navigateToSignup() async {
    if (!mounted || _hasNavigated) {
      return;
    }
    _hasNavigated = true;
    final storedAccount = await DemoSessionStore.load().timeout(
      const Duration(milliseconds: 250),
      onTimeout: () => null,
    );
    if (!mounted) return;
    final account = storedAccount == null
        ? null
        : await DemoProfileStore.load(storedAccount);
    if (!mounted) return;
    final restored = kDebugMode && account != null;
    final destination = !restored
        ? const SignupView()
        : demoDashboardFor(account);
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => destination));
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final logoWidth = (size.shortestSide * 0.26).clamp(72.0, 112.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/s_logo_crimson.png',
                width: logoWidth,
                fit: BoxFit.contain,
              ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Sabsudhrega',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)!.tagline,
                style: TextStyle(
                  fontSize: (size.width * 0.04).clamp(13.0, 18.0),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.6,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: size.height * 0.06),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return _FanRotor(angle: _controller.value * 2 * math.pi);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FanRotor extends StatelessWidget {
  const _FanRotor({required this.angle});

  final double angle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(painter: _FanRotorPainter(angle: angle)),
    );
  }
}

class _FanRotorPainter extends CustomPainter {
  _FanRotorPainter({required this.angle});

  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.shortestSide / 2 - 2;
    final bladeInner = outerRadius * 0.22;
    final bladeLength = outerRadius * 0.72;
    final bladeHeight = outerRadius * 0.34;

    final bladePaint = Paint()
      ..color = AppColors.brand
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 2);
      final rect = Rect.fromLTWH(
        bladeInner,
        -bladeHeight / 2,
        bladeLength,
        bladeHeight,
      );
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(bladeHeight / 2),
      );
      canvas.drawRRect(rrect, bladePaint);
      canvas.restore();
    }
    canvas.restore();

    // Stationary central bolt/nut on top.
    final boltRadius = outerRadius * 0.26;
    final nutPaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final holePaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Hex nut
    final hexPath = Path();
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3 - math.pi / 6;
      final p = Offset(
        center.dx + boltRadius * math.cos(a),
        center.dy + boltRadius * math.sin(a),
      );
      if (i == 0) {
        hexPath.moveTo(p.dx, p.dy);
      } else {
        hexPath.lineTo(p.dx, p.dy);
      }
    }
    hexPath.close();
    canvas.drawPath(hexPath, nutPaint);

    // Bolt hole
    canvas.drawCircle(center, boltRadius * 0.42, holePaint);
  }

  @override
  bool shouldRepaint(covariant _FanRotorPainter oldDelegate) {
    return oldDelegate.angle != angle;
  }
}
