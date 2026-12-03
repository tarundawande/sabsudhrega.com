import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = List.generate(10, (i) {
      final n = i + 1;
      return (q: _q(l10n, n), a: _a(l10n, n));
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.helpTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              title: Text(
                item.q,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: Text(
                    item.a,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _q(AppLocalizations l10n, int n) {
    switch (n) {
      case 1:
        return l10n.faqQ1;
      case 2:
        return l10n.faqQ2;
      case 3:
        return l10n.faqQ3;
      case 4:
        return l10n.faqQ4;
      case 5:
        return l10n.faqQ5;
      case 6:
        return l10n.faqQ6;
      case 7:
        return l10n.faqQ7;
      case 8:
        return l10n.faqQ8;
      case 9:
        return l10n.faqQ9;
      default:
        return l10n.faqQ10;
    }
  }

  String _a(AppLocalizations l10n, int n) {
    switch (n) {
      case 1:
        return l10n.faqA1;
      case 2:
        return l10n.faqA2;
      case 3:
        return l10n.faqA3;
      case 4:
        return l10n.faqA4;
      case 5:
        return l10n.faqA5;
      case 6:
        return l10n.faqA6;
      case 7:
        return l10n.faqA7;
      case 8:
        return l10n.faqA8;
      case 9:
        return l10n.faqA9;
      default:
        return l10n.faqA10;
    }
  }
}
