import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

class WorkspacePanel extends StatelessWidget {
  const WorkspacePanel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(14), child: child),
  );
}

/// Natural-height columns: a translated label never has to fit an aspect ratio.
class WorkspaceGrid extends StatelessWidget {
  const WorkspaceGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.minWidth = 126,
  });
  final List<Widget> children;
  final int columns;
  final double minWidth;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppSpacing.sm;
      final min = MediaQuery.textScalerOf(context).scale(minWidth);
      final count = ((constraints.maxWidth + gap) / (min + gap)).floor().clamp(
        1,
        columns,
      );
      return Column(
        spacing: gap,
        children: [
          for (var start = 0; start < children.length; start += count)
            IntrinsicHeight(
              child: Row(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < count; col++)
                    Expanded(
                      child: start + col < children.length
                          ? children[start + col]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class WorkspaceMetric extends StatelessWidget {
  const WorkspaceMetric({super.key, required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: text.headlineSmall),
            const SizedBox(height: 4),
            Text(label, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class WorkspaceRow extends StatelessWidget {
  const WorkspaceRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.brand),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: onTap == null
          ? null
          : const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textSecondary,
            ),
    ),
  );
}
