import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/auth_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/account_type_selection_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/service_professional_account_selection_screen.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_dashboard_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.identityType,
    required this.identifier,
    this.intent = AuthIntent.customerAccess,
  });

  final AuthIdentityType identityType;
  final String identifier;
  final AuthIntent intent;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  String? _error;
  int _secondsRemaining = 30;
  Timer? _timer;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  String get _normalizedIdentifier {
    if (widget.identityType == AuthIdentityType.mobile) {
      return DemoAccountRepository.normalizeMobile(widget.identifier);
    }
    return DemoAccountRepository.normalizeEmail(widget.identifier);
  }

  Future<void> _verify() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      setState(() => _error = 'Enter the 6-digit OTP.');
      return;
    }

    if (!DemoAccountRepository.isDemoAuthEnabled) {
      setState(() => _error = 'Demo authentication is disabled in this build.');
      return;
    }

    if (!DemoAccountRepository.verifyOtp(otp)) {
      setState(() => _error = 'Incorrect OTP. Use 123456 for the demo.');
      return;
    }

    setState(() {
      _error = null;
      _isVerifying = true;
    });

    final identity = VerifiedIdentity(
      type: widget.identityType,
      value: _normalizedIdentifier,
    );
    final account = await DemoSessionStore.lookup(identity);

    if (!mounted) {
      return;
    }

    setState(() => _isVerifying = false);

    if (account != null) {
      await DemoSessionStore.save(account);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => demoDashboardFor(account)),
      );
      return;
    }

    final verifiedMobile = widget.identityType == AuthIdentityType.mobile
        ? _normalizedIdentifier
        : null;
    final verifiedEmail =
        widget.identityType == AuthIdentityType.email ||
            widget.identityType == AuthIdentityType.google
        ? _normalizedIdentifier
        : null;

    if (widget.intent == AuthIntent.providerRegistration) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ServiceProfessionalAccountSelectionScreen(
            verifiedMobile: verifiedMobile,
            verifiedEmail: verifiedEmail,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AccountTypeSelectionScreen(
          verifiedMobile: verifiedMobile,
          verifiedEmail: verifiedEmail,
        ),
      ),
    );
  }

  void _resend() {
    if (_secondsRemaining > 0) {
      return;
    }
    _startTimer();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Demo OTP resent: 123456')));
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
          l10n.otpVerificationTitle,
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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.otpVerificationTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _normalizedIdentifier,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.subtle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Demo OTP: 123456',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (_) => setState(() => _error = null),
                    onSubmitted: (_) => _verify(),
                    decoration: InputDecoration(
                      labelText: 'OTP',
                      hintText: '123456',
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
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isVerifying ? null : _verify,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(l10n.verifyButton),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: _secondsRemaining == 0 ? _resend : null,
                      child: Text(
                        _secondsRemaining == 0
                            ? l10n.resendOtp
                            : 'Resend in $_secondsRemaining s',
                        style: TextStyle(
                          color: _secondsRemaining == 0
                              ? AppColors.brand
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
