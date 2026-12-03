import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/service_catalog.dart';
import '../../auth/presentation/signup_view.dart';
import '../data/saved_professionals_repository.dart';
import '../domain/customer_discovery_models.dart';

Future<bool> discoveryAccess(BuildContext context, bool guest) async {
  if (!guest) return true;
  final l = AppLocalizations.of(context)!;
  final proceed = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(l.loginRequiredTitle),
      content: Text(l.loginRequiredMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d, false),
          child: Text(l.cancelButton),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(d, true),
          child: Text(l.loginButton),
        ),
      ],
    ),
  );
  if (proceed == true && context.mounted) {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignupView()),
    );
  }
  return false;
}

IconData tradeIcon(String id) => switch (id) {
  'ac-cooling' => Icons.ac_unit,
  'plumbing' => Icons.plumbing,
  'electrical' => Icons.electrical_services,
  'painting' => Icons.format_paint_outlined,
  'carpentry' => Icons.carpenter_outlined,
  'it-networking' => Icons.router_outlined,
  'appliance-repair' => Icons.kitchen_outlined,
  _ => Icons.construction,
};

class DiscoveryCategories extends StatelessWidget {
  const DiscoveryCategories({
    super.key,
    required this.items,
    required this.onSelect,
  });
  final List<ServiceCategory> items;
  final ValueChanged<ServiceCategory> onSelect;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, b) {
      final scaled = MediaQuery.textScalerOf(c).scale(14) / 14;
      final n = (b.maxWidth / (100 * scaled)).floor().clamp(1, 5);
      final w = (b.maxWidth - (n - 1) * 8) / n;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final cat in items)
            SizedBox(
              width: w,
              child: Material(
                color: AppColors.subtle,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: ValueKey('category-${cat.id}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onSelect(cat),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 4,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          tradeIcon(cat.id),
                          color: AppColors.brandDark,
                          size: 24,
                        ),
                        const SizedBox(height: 6),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                MediaQuery.textScalerOf(c).scale(14) * 2.7,
                          ),
                          child: Center(
                            child: Text(
                              cat.localized(
                                Localizations.localeOf(c).languageCode,
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(c).textTheme.labelLarge,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class ProviderPortrait extends StatelessWidget {
  const ProviderPortrait(this.person, {super.key, this.size = 48});
  final CustomerProfessional person;
  final double size;
  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child:
          person.accountType == ProfessionalAccountType.serviceProviderCompany
          ? Text(
              person.name
                  .split(' ')
                  .take(2)
                  .map((w) => w.characters.first)
                  .join(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.brandDark,
              ),
            )
          : Text(
              person.name.characters.first,
              style: const TextStyle(
                color: AppColors.brandDark,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: AppColors.accentSurface,
        child: SizedBox.square(
          dimension: size,
          child: person.imageUrl == null
              ? fallback
              : Image.asset(
                  person.imageUrl!,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -.5),
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class SaveProvider extends StatefulWidget {
  const SaveProvider(this.person, {super.key, required this.isGuest});
  final CustomerProfessional person;
  final bool isGuest;
  @override
  State<SaveProvider> createState() => _SaveState();
}

class _SaveState extends State<SaveProvider> {
  static const repo = DemoSavedProfessionalsRepository();
  bool busy = false, saved = false;
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (widget.isGuest) return;
    try {
      final all = await repo.loadSaved();
      if (mounted) {
        setState(() => saved = all.any((p) => p.id == widget.person.id));
      }
    } catch (_) {
      /* A write will surface a storage error. */
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return IconButton(
      key: ValueKey('save-${widget.person.id}'),
      tooltip:
          '${saved ? l.discoverSaved : l.discoverSave}: ${widget.person.name}',
      onPressed: busy
          ? null
          : () async {
              if (widget.isGuest) {
                final login = await showDialog<bool>(
                  context: c,
                  builder: (d) => AlertDialog(
                    title: Text(l.loginRequiredTitle),
                    content: Text(l.loginRequiredMessage),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(d, false),
                        child: Text(l.cancelButton),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(d, true),
                        child: Text(l.loginButton),
                      ),
                    ],
                  ),
                );
                if (login == true && c.mounted) {
                  await Navigator.push(
                    c,
                    MaterialPageRoute(builder: (_) => const SignupView()),
                  );
                }
                return;
              }
              setState(() => busy = true);
              try {
                await repo.save(widget.person.id);
                if (mounted) {
                  setState(() => saved = true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${l.discoverSaved}: ${widget.person.name}',
                      ),
                    ),
                  );
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l.discoverLoadError)));
                }
              } finally {
                if (mounted) setState(() => busy = false);
              }
            },
      icon: Icon(
        saved ? Icons.bookmark : Icons.bookmark_border,
        color: AppColors.brandDark,
      ),
    );
  }
}

class DiscoveryMessage extends StatelessWidget {
  const DiscoveryMessage(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.travel_explore, color: AppColors.brandDark),
        const SizedBox(height: 8),
        Text(text, textAlign: TextAlign.center),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}
