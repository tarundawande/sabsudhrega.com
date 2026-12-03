import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

/// Shared Sabsudhrega registration styling and small building blocks used by
/// every registration flow (Individual Customer, Individual Technician, ...).
///
/// Keeping these in one place guarantees identical branding, input heights
/// and spacing across account types without duplicating widget code.
const Color brandRed = AppColors.brand;
const Color warmOffWhite = AppColors.background;
const Color ink = AppColors.textPrimary;
const Color muted = AppColors.textSecondary;
const Color fieldBorder = AppColors.border;
const Color chipBackground = AppColors.subtle;

InputDecoration registrationInputDecoration({
  String? hint,
  String? errorText,
  Widget? suffixIcon,
  bool hideCounter = false,
}) {
  return InputDecoration(
    hintText: hint,
    errorText: errorText,
    suffixIcon: suffixIcon,
    counterText: hideCounter ? '' : null,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    hintStyle: const TextStyle(
      color: AppColors.textSecondary,
      fontSize: 14.5,
      height: 1.3,
    ),
    errorStyle: const TextStyle(fontSize: 12.5, height: 1.3),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: fieldBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: fieldBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: brandRed, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1.4),
    ),
  );
}

/// Label + optional helper layout used above every registration input.
class RegistrationFieldLabel extends StatelessWidget {
  const RegistrationFieldLabel({
    super.key,
    required this.label,
    this.requiredMark = false,
    this.optionalChip,
  });

  final String label;
  final bool requiredMark;
  final String? optionalChip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: ink,
              height: 1.3,
            ),
          ),
        ),
        if (requiredMark)
          const Text(
            ' *',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: brandRed,
            ),
          ),
        const Spacer(),
        if (optionalChip != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: chipBackground,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              optionalChip!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: muted,
              ),
            ),
          ),
      ],
    );
  }
}

/// Wraps a field with its label, required mark and spacing.
Widget labeledRegistrationField({
  required String label,
  required Widget field,
  bool requiredMark = false,
  String? optionalChip,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RegistrationFieldLabel(
        label: label,
        requiredMark: requiredMark,
        optionalChip: optionalChip,
      ),
      const SizedBox(height: 6),
      field,
    ],
  );
}

/// Crimson-accented section heading with an optional helper subtitle.
class RegistrationSectionHeader extends StatelessWidget {
  const RegistrationSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: brandRed,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: ink,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Text(
              subtitle!,
              style: const TextStyle(fontSize: 13.5, color: muted, height: 1.4),
            ),
          ),
        ],
      ],
    );
  }
}

/// Small "Verified" pill used next to OTP-verified contact details.
class RegistrationVerifiedChip extends StatelessWidget {
  const RegistrationVerifiedChip({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: brandRed.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 13, color: brandRed),
          const SizedBox(width: 4),
          Text(
            l10n.verifiedIndicator,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: brandRed,
            ),
          ),
        ],
      ),
    );
  }
}

/// Read-only display of a verified mobile number or email address. These
/// values come from OTP verification and are never re-entered by the user.
class RegistrationVerifiedContactField extends StatelessWidget {
  const RegistrationVerifiedContactField({
    super.key,
    required this.icon,
    required this.value,
    required this.l10n,
  });

  final IconData icon;
  final String value;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fieldBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: muted, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: ink,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          RegistrationVerifiedChip(l10n: l10n),
        ],
      ),
    );
  }
}

/// Localized label for a saved address (`home` / `office` / `other`).
String addressLabelFor(String code, AppLocalizations l10n) {
  switch (code) {
    case 'office':
      return l10n.officeLabel;
    case 'other':
      return l10n.otherLabel;
    default:
      return l10n.homeLabel;
  }
}

/// White card used by every registration review screen.
class RegistrationReviewCard extends StatelessWidget {
  const RegistrationReviewCard({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// Label/value row that collapses to a column on very narrow screens.
class RegistrationReviewRow extends StatelessWidget {
  const RegistrationReviewRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final displayValue = value.trim().isEmpty ? '—' : value.trim();
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelText = Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: ink,
            fontSize: 13.5,
            height: 1.35,
          ),
        );
        final valueText = Text(
          displayValue,
          style: const TextStyle(color: muted, fontSize: 14, height: 1.35),
        );

        if (constraints.maxWidth < 380) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [labelText, const SizedBox(height: 2), valueText],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 150, child: labelText),
              const SizedBox(width: 8),
              Expanded(child: valueText),
            ],
          ),
        );
      },
    );
  }
}
