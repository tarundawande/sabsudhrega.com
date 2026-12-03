import 'package:flutter/material.dart';

import 'customer_activity.dart';
import '../data/marketplace_store.dart';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/public_profile_models.dart';
import '../data/public_professional_repository.dart';
import 'discovery_widgets.dart';
import 'request_service_screen.dart';

String profileLanguage(BuildContext c) =>
    Localizations.localeOf(c).languageCode;
String publicText(BuildContext c, PublicCopy copy) =>
    copy.text(profileLanguage(c));
String profileDate(BuildContext c, DateTime date) =>
    DateFormat.yMMMd(profileLanguage(c)).format(date);
String publicPrice(BuildContext c, PublicService s) {
  final l = AppLocalizations.of(c)!;
  final label = switch (s.priceBasis) {
    PublicPriceBasis.fixed => l.p1bFixed,
    PublicPriceBasis.starting => l.p1bStarting,
    PublicPriceBasis.inspection => l.p1bInspection,
    PublicPriceBasis.quotation => l.p1bQuotation,
  };
  return s.amountInr == null
      ? label
      : '$label · ${NumberFormat.currency(locale: profileLanguage(c), symbol: '₹', decimalDigits: 0).format(s.amountInr)}';
}

Future<T?> profilePush<T>(BuildContext c, Widget page) {
  FocusManager.instance.primaryFocus?.unfocus();
  return Navigator.push<T>(c, MaterialPageRoute(builder: (_) => page));
}

class ProfileRecordPage extends StatefulWidget {
  const ProfileRecordPage({
    super.key,
    required this.providerId,
    required this.repository,
    required this.content,
    this.title,
    this.bottom,
    this.actions,
  });
  final String providerId;
  final PublicProfessionalRepository repository;
  final String? title;
  final Widget Function(BuildContext, PublicProfessionalProfile) content;
  final Widget Function(BuildContext, PublicProfessionalProfile)? bottom;
  final List<Widget> Function(BuildContext, PublicProfessionalProfile)? actions;
  @override
  State<ProfileRecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<ProfileRecordPage> {
  late Future<PublicProfessionalProfile?> future = widget.repository.find(
    widget.providerId,
  );
  @override
  void didUpdateWidget(ProfileRecordPage old) {
    super.didUpdateWidget(old);
    if (old.providerId != widget.providerId ||
        old.repository != widget.repository) {
      future = widget.repository.find(widget.providerId);
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return FutureBuilder<PublicProfessionalProfile?>(
      future: future,
      builder: (c, s) {
        final p = s.data?.identity.id == widget.providerId ? s.data : null;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.title ??
                  (p?.isCompany == true ? l.p1bCompany : l.p1bProfile),
            ),
            actions: p == null ? null : widget.actions?.call(c, p),
          ),
          body: s.hasError
              ? Center(
                  child: DiscoveryMessage(
                    l.p1bRetry,
                    action: l.discoverRetry,
                    onAction: () => setState(() {
                      future = widget.repository.find(widget.providerId);
                    }),
                  ),
                )
              : s.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : p == null
              ? Center(
                  child: DiscoveryMessage(
                    l.discoverUnavailable,
                    action: l.discoverBrowse,
                    onAction: () => Navigator.maybePop(c),
                  ),
                )
              : widget.content(c, p),
          bottomNavigationBar: p == null ? null : widget.bottom?.call(c, p),
        );
      },
    );
  }
}

class ProfileSection extends StatelessWidget {
  const ProfileSection({
    super.key,
    required this.title,
    required this.child,
    this.action,
    this.onAction,
  });
  final String title;
  final Widget child;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: Theme.of(c).textTheme.titleLarge),
            if (action != null)
              TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

class PublicPhoto extends StatelessWidget {
  const PublicPhoto(
    this.asset, {
    super.key,
    this.aspect = 4 / 3,
    this.onTap,
    this.contain = false,
  });
  final String? asset;
  final double aspect;
  final VoidCallback? onTap;
  final bool contain;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    final fallback = ColoredBox(
      color: AppColors.subtle,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.textSecondary,
              ),
              Text(l.p1bPhotoUnavailable, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Material(
        color: AppColors.subtle,
        child: InkWell(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: aspect,
            child: asset == null
                ? fallback
                : Image.asset(
                    asset!,
                    fit: contain ? BoxFit.contain : BoxFit.cover,
                    semanticLabel: l.p1bPhotos,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}

class ProfileFact extends StatelessWidget {
  const ProfileFact(
    this.label,
    this.value, {
    super.key,
    this.icon = Icons.info_outline,
  });
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.brandDark),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(c).textTheme.labelLarge),
              Text(value, style: Theme.of(c).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    ),
  );
}

class PublicActions extends StatelessWidget {
  const PublicActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.onChat,
  });
  final String primaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback? onChat;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: LayoutBuilder(
            builder: (c, b) {
              final primary = FilledButton(
                onPressed: onPrimary,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(primaryLabel, textAlign: TextAlign.center),
                ),
              );
              final chat = OutlinedButton.icon(
                onPressed: onChat,
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
                label: Text(l.p1bChat),
              );
              if (MediaQuery.textScalerOf(c).scale(14) > 21) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [primary, if (onChat != null) chat],
                );
              }
              return Row(
                children: [
                  if (onChat != null) ...[chat, const SizedBox(width: 8)],
                  Expanded(child: primary),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class ProfileJourney {
  const ProfileJourney({
    this.isGuest = false,
    this.location,
    this.selectedService,
    this.selectedServiceId,
  });
  final bool isGuest;
  final String? location, selectedService, selectedServiceId;
  Future<void> request(
    BuildContext c,
    PublicProfessionalProfile p, {
    PublicService? service,
    bool quotation = false,
  }) async {
    if (!await discoveryAccess(c, isGuest) || !c.mounted) return;
    final lang = profileLanguage(c);
    await profilePush(
      c,
      RequestServiceScreen(
        serviceName:
            service?.title.text(lang) ??
            selectedService ??
            p.identity.services.firstOrNull,
        professionalName: p.identity.name,
        initialAddress: location,
        professionalId: p.identity.id,
        serviceId: service?.id ?? selectedServiceId,
        professionalType: p.isCompany
            ? 'Service Provider Company'
            : 'Individual Technician',
        enquiryKind: quotation ? 'quotation' : 'service',
      ),
    );
  }

  Future<void> chat(BuildContext c, PublicProfessionalProfile p) async {
    final l = AppLocalizations.of(c)!;
    if (!isGuest) {
      final s = await MarketplaceStore.current();
      final rows = await s?.list() ?? [];
      if (!c.mounted) return;
      final threads = rows
          .where((r) => r.canMessage && r.matchedId == p.identity.id)
          .toList();
      if (threads.isNotEmpty) {
        await profilePush(
          c,
          threads.length == 1
              ? JobThread(threads.single.id)
              : CustomerActivity(ActivityView.inbox, provider: p.identity.id),
        );
        return;
      }
    }
    await showDialog<void>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text('${l.p1bChat} · ${p.identity.name}'),
        content: Text(l.p1bChatBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: Text(l.closeButton),
          ),
        ],
      ),
    );
  }
}

Future<void> explainPublicVerification(BuildContext c) async {
  final l = AppLocalizations.of(c)!;
  await showModalBottomSheet<void>(
    context: c,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (d) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.p1bVerification, style: Theme.of(d).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l.p1bVerificationBody),
          ],
        ),
      ),
    ),
  );
}

Future<void> sharePublicProfile(
  BuildContext c,
  PublicProfessionalProfile p,
) async {
  final l = AppLocalizations.of(c)!;
  final reference = 'SabSudhrega demo • ${p.identity.name} • ${p.identity.id}';
  await showModalBottomSheet<void>(
    context: c,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (d) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.p1bShare, style: Theme.of(d).textTheme.titleLarge),
            Text(p.identity.name),
            const SizedBox(height: 8),
            Text(l.p1bShareBody),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: reference));
                if (d.mounted) {
                  Navigator.pop(d);
                  ScaffoldMessenger.of(c)
                      .showSnackBar(SnackBar(content: Text(l.p1bCopied)));
                }
              },
              icon: const Icon(Icons.copy_outlined),
              label: Text(l.p1bCopy),
            ),
          ],
        ),
      ),
    ),
  );
}

class PublicProfileReportScreen extends StatefulWidget {
  const PublicProfileReportScreen({super.key, required this.provider});
  final PublicProfessionalProfile provider;
  @override
  State<PublicProfileReportScreen> createState() => _ReportState();
}

class _ReportState extends State<PublicProfileReportScreen> {
  final input = TextEditingController();
  final form = GlobalKey<FormState>();
  bool busy = false;
  static const store = PublicProfileDraftStore();
  @override
  void initState() {
    super.initState();
    store.load(widget.provider.identity.id).then((value) {
      if (mounted && input.text.isEmpty) input.text = value ?? '';
    });
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.p1bReport)),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.provider.identity.name,
              style: Theme.of(c).textTheme.titleLarge,
            ),
            Text(l.p1bReportHint),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('public-report-input'),
              controller: input,
              maxLines: 5,
              maxLength: 1000,
              validator: (s) =>
                  (s ?? '').trim().length < 10 ? l.p1bEnterReport : null,
              decoration: InputDecoration(labelText: l.p1bReport),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (!form.currentState!.validate()) return;
                      setState(() => busy = true);
                      try {
                        await store.save(
                          widget.provider.identity.id,
                          input.text.trim(),
                        );
                        if (c.mounted) {
                          ScaffoldMessenger.of(c).showSnackBar(
                            SnackBar(content: Text(l.p1bDraftSaved)),
                          );
                        }
                      } catch (_) {
                        if (c.mounted) {
                          ScaffoldMessenger.of(c).showSnackBar(
                            SnackBar(content: Text(l.discoverLoadError)),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => busy = false);
                      }
                    },
              child: Text(l.p1bSaveDraft),
            ),
          ],
        ),
      ),
    );
  }
}
