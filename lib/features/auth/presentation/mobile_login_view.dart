import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/verified_identity.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/auth_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/otp_verification_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class MobileLoginView extends StatefulWidget {
  const MobileLoginView({super.key, this.intent = AuthIntent.customerAccess});

  final AuthIntent intent;

  @override
  State<MobileLoginView> createState() => _MobileLoginViewState();
}

class _MobileLoginViewState extends State<MobileLoginView> {
  final TextEditingController _mobileController = TextEditingController();
  String? _error;
  bool _hasInteracted = false;
  String _selectedCountry = 'India';

  final List<Map<String, String>> _countries = const [
    {'name': 'India', 'dial': '+91', 'flag': '🇮🇳'},
    {'name': 'United States', 'dial': '+1', 'flag': '🇺🇸'},
    {'name': 'Canada', 'dial': '+1', 'flag': '🇨🇦'},
    {'name': 'United Kingdom', 'dial': '+44', 'flag': '🇬🇧'},
    {'name': 'Australia', 'dial': '+61', 'flag': '🇦🇺'},
    {'name': 'New Zealand', 'dial': '+64', 'flag': '🇳🇿'},
    {'name': 'Singapore', 'dial': '+65', 'flag': '🇸🇬'},
    {'name': 'Malaysia', 'dial': '+60', 'flag': '🇲🇾'},
    {'name': 'United Arab Emirates', 'dial': '+971', 'flag': '🇦🇪'},
    {'name': 'Saudi Arabia', 'dial': '+966', 'flag': '🇸🇦'},
    {'name': 'Qatar', 'dial': '+974', 'flag': '🇶🇦'},
    {'name': 'Kuwait', 'dial': '+965', 'flag': '🇰🇼'},
    {'name': 'Bahrain', 'dial': '+973', 'flag': '🇧🇭'},
    {'name': 'Oman', 'dial': '+968', 'flag': '🇴🇲'},
    {'name': 'Pakistan', 'dial': '+92', 'flag': '🇵🇰'},
    {'name': 'Bangladesh', 'dial': '+880', 'flag': '🇧🇩'},
    {'name': 'Sri Lanka', 'dial': '+94', 'flag': '🇱🇰'},
    {'name': 'Nepal', 'dial': '+977', 'flag': '🇳🇵'},
    {'name': 'China', 'dial': '+86', 'flag': '🇨🇳'},
    {'name': 'Japan', 'dial': '+81', 'flag': '🇯🇵'},
    {'name': 'South Korea', 'dial': '+82', 'flag': '🇰🇷'},
    {'name': 'Hong Kong', 'dial': '+852', 'flag': '🇭🇰'},
    {'name': 'Taiwan', 'dial': '+886', 'flag': '🇹🇼'},
    {'name': 'Thailand', 'dial': '+66', 'flag': '🇹🇭'},
    {'name': 'Vietnam', 'dial': '+84', 'flag': '🇻🇳'},
    {'name': 'Indonesia', 'dial': '+62', 'flag': '🇮🇩'},
    {'name': 'Philippines', 'dial': '+63', 'flag': '🇵🇭'},
    {'name': 'Turkey', 'dial': '+90', 'flag': '🇹🇷'},
    {'name': 'Russia', 'dial': '+7', 'flag': '🇷🇺'},
    {'name': 'Ukraine', 'dial': '+380', 'flag': '🇺🇦'},
    {'name': 'Germany', 'dial': '+49', 'flag': '🇩🇪'},
    {'name': 'France', 'dial': '+33', 'flag': '🇫🇷'},
    {'name': 'Spain', 'dial': '+34', 'flag': '🇪🇸'},
    {'name': 'Italy', 'dial': '+39', 'flag': '🇮🇹'},
    {'name': 'Netherlands', 'dial': '+31', 'flag': '🇳🇱'},
    {'name': 'Belgium', 'dial': '+32', 'flag': '🇧🇪'},
    {'name': 'Switzerland', 'dial': '+41', 'flag': '🇨🇭'},
    {'name': 'Austria', 'dial': '+43', 'flag': '🇦🇹'},
    {'name': 'Sweden', 'dial': '+46', 'flag': '🇸🇪'},
    {'name': 'Norway', 'dial': '+47', 'flag': '🇳🇴'},
    {'name': 'Denmark', 'dial': '+45', 'flag': '🇩🇰'},
    {'name': 'Finland', 'dial': '+358', 'flag': '🇫🇮'},
    {'name': 'Poland', 'dial': '+48', 'flag': '🇵🇱'},
    {'name': 'Czech Republic', 'dial': '+420', 'flag': '🇨🇿'},
    {'name': 'Portugal', 'dial': '+351', 'flag': '🇵🇹'},
    {'name': 'Greece', 'dial': '+30', 'flag': '🇬🇷'},
    {'name': 'Ireland', 'dial': '+353', 'flag': '🇮🇪'},
    {'name': 'Hungary', 'dial': '+36', 'flag': '🇭🇺'},
    {'name': 'Romania', 'dial': '+40', 'flag': '🇷🇴'},
    {'name': 'Bulgaria', 'dial': '+359', 'flag': '🇧🇬'},
    {'name': 'Croatia', 'dial': '+385', 'flag': '🇭🇷'},
    {'name': 'Serbia', 'dial': '+381', 'flag': '🇷🇸'},
    {'name': 'Israel', 'dial': '+972', 'flag': '🇮🇱'},
    {'name': 'Egypt', 'dial': '+20', 'flag': '🇪🇬'},
    {'name': 'South Africa', 'dial': '+27', 'flag': '🇿🇦'},
    {'name': 'Nigeria', 'dial': '+234', 'flag': '🇳🇬'},
    {'name': 'Kenya', 'dial': '+254', 'flag': '🇰🇪'},
    {'name': 'Ghana', 'dial': '+233', 'flag': '🇬🇭'},
    {'name': 'Brazil', 'dial': '+55', 'flag': '🇧🇷'},
    {'name': 'Mexico', 'dial': '+52', 'flag': '🇲🇽'},
    {'name': 'Argentina', 'dial': '+54', 'flag': '🇦🇷'},
    {'name': 'Chile', 'dial': '+56', 'flag': '🇨🇱'},
    {'name': 'Colombia', 'dial': '+57', 'flag': '🇨🇴'},
    {'name': 'Peru', 'dial': '+51', 'flag': '🇵🇪'},
  ];

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  bool get _isValid {
    final digits = _digitsOnly(_mobileController.text);
    if (digits.isEmpty) {
      return false;
    }
    if (_selectedCountry == 'India') {
      return digits.length == 10;
    }
    return digits.length >= 7 && digits.length <= 15;
  }

  bool _validate() {
    _hasInteracted = true;
    final digits = _digitsOnly(_mobileController.text);
    if (digits.isEmpty) {
      setState(() => _error = 'Enter your mobile number.');
      return false;
    }
    if (_selectedCountry == 'India' && digits.length != 10) {
      setState(() => _error = 'Enter a valid 10-digit mobile number.');
      return false;
    }
    if (digits.length < 7 || digits.length > 15) {
      setState(() => _error = 'Enter a valid mobile number.');
      return false;
    }
    setState(() => _error = null);
    return true;
  }

  void _onContinue() {
    if (!_validate()) {
      return;
    }
    final digits = _digitsOnly(_mobileController.text);
    final country = _countries.firstWhere(
      (item) => item['name'] == _selectedCountry,
    );
    final normalizedMobile = '${country['dial']}$digits';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(
          identityType: AuthIdentityType.mobile,
          identifier: normalizedMobile,
          intent: widget.intent,
        ),
      ),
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
          l10n.mobileLoginTitle,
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
                    l10n.mobileLoginTitle,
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
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 112,
                          maxWidth: 112,
                          minHeight: 68,
                          maxHeight: 68,
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButton<String>(
                            value: _selectedCountry,
                            isExpanded: true,
                            isDense: true,
                            menuMaxHeight: 280,
                            underline: const SizedBox.shrink(),
                            padding: EdgeInsets.zero,
                            icon: const SizedBox.shrink(),
                            alignment: Alignment.center,
                            selectedItemBuilder: (context) {
                              return _countries.map((country) {
                                return FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        country['flag']!,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        country['dial']!,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                );
                              }).toList();
                            },
                            items: _countries
                                .map(
                                  (country) => DropdownMenuItem<String>(
                                    value: country['name'],
                                    child: Text(
                                      '${country['flag']} ${country['dial']}',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedCountry = value;
                                  _validate();
                                });
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: 68,
                            maxHeight: 68,
                          ),
                          child: TextField(
                            controller: _mobileController,
                            keyboardType: TextInputType.number,
                            textAlignVertical: TextAlignVertical.center,
                            expands: true,
                            maxLines: null,
                            minLines: null,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 10,
                            onChanged: (_) {
                              setState(() {
                                _hasInteracted = true;
                                final digits = _digitsOnly(
                                  _mobileController.text,
                                );
                                if (digits.isEmpty) {
                                  _error = null;
                                } else if (_selectedCountry == 'India' &&
                                    digits.length != 10) {
                                  _error =
                                      'Enter a valid 10-digit mobile number.';
                                } else if (digits.length < 7 ||
                                    digits.length > 15) {
                                  _error = 'Enter a valid mobile number.';
                                } else {
                                  _error = null;
                                }
                              });
                            },
                            onSubmitted: (_) => _onContinue(),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 0,
                              ),
                              counterText: '',
                              counter: const SizedBox.shrink(),
                              labelText: l10n.mobileNumberLabel,
                              hintText: '9876543210',
                              errorText: _hasInteracted ? _error : null,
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
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_digitsOnly(_mobileController.text).length}/10',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
