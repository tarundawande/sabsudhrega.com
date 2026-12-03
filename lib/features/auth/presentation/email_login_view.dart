import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/auth_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/otp_verification_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_account_picker_screen.dart';
import 'package:sabsudhrega_frontend/core/validation/contact_validators.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class EmailLoginView extends StatefulWidget {
  const EmailLoginView({super.key, this.intent = AuthIntent.customerAccess});

  final AuthIntent intent;

  @override
  State<EmailLoginView> createState() => _EmailLoginViewState();
}

class _EmailLoginViewState extends State<EmailLoginView> {
  final TextEditingController _emailController = TextEditingController();
  String? _error;
  bool _showManualEmail = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String get _trimmedEmail => _emailController.text.trim();

  bool get _isValid {
    final value = _trimmedEmail;
    if (value.isEmpty) {
      return false;
    }
    final emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );
    return emailRegex.hasMatch(value);
  }

  bool _validate() {
    final value = _trimmedEmail;
    final error = EmailValidator.validate(
      value,
      required: true,
      l10n: AppLocalizations.of(context),
    );
    setState(() => _error = error);
    return error == null;
  }

  void _onContinue() {
    if (!_validate()) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(
          identityType: AuthIdentityType.email,
          identifier: _trimmedEmail,
          intent: widget.intent,
        ),
      ),
    );
  }

  void _chooseGoogleAccount() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DemoAccountPickerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.emailLoginTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.emailLoginTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.tagline,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _chooseGoogleAccount,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.textPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const _GoogleLogo(),
                          const SizedBox(width: 12),
                          const Flexible(
                            child: Text(
                              'Continue with Google',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose Google Account',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_showManualEmail) ...[
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        setState(() {
                          final value = _trimmedEmail;
                          if (value.isEmpty) {
                            _error = null;
                          } else {
                            final emailRegex = RegExp(
                              r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
                            );
                            _error = emailRegex.hasMatch(value)
                                ? null
                                : 'Enter a valid email address.';
                          }
                        });
                      },
                      onSubmitted: (_) => _onContinue(),
                      decoration: InputDecoration(
                        labelText: l10n.emailLabel,
                        hintText: l10n.mobileOrEmailHint.split(' or ').last,
                        prefixIcon: const Icon(Icons.email_outlined),
                        errorText: _error,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.brand,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isValid ? _onContinue : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brand,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.brand.withValues(
                            alpha: 0.38,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(l10n.continueButton),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _showManualEmail = false),
                        child: const Text(
                          'Use Google account instead',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _showManualEmail = true),
                        child: const Text(
                          'Use another email',
                          style: TextStyle(
                            color: AppColors.brand,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: const Size(18, 18), painter: _GoogleLogoPainter());
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final double stroke = s * 0.2;
    final double radius = s * 0.4;
    final Offset center = Offset(s / 2, s / 2);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -0.75,
      1.5,
      false,
      arcPaint(const Color(0xFF4285F4)),
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      2.35,
      1.5,
      false,
      arcPaint(const Color(0xFFEA4335)),
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.9,
      1.0,
      false,
      arcPaint(const Color(0xFFFBBC05)),
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0.75,
      1.6,
      false,
      arcPaint(const Color(0xFF34A853)),
    );

    final Paint bar = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(center.dx, center.dy - stroke / 2, radius * 0.95, stroke),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
