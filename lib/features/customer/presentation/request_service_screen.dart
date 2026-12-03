import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/data/demo_profile_store.dart';
import '../../auth/data/demo_session_store.dart';

import '../data/marketplace_store.dart';
import '../domain/service_coverage.dart';
import '../domain/public_profile_models.dart';
import 'marketplace_tracking.dart';

class RequestServiceScreen extends StatefulWidget {
  const RequestServiceScreen({
    super.key,
    this.serviceName,
    this.initialTrade,
    this.professionalName,
    this.initialAddress,
    this.professionalId,
    this.serviceId,
    this.professionalType = 'Individual Technician',
    this.enquiryKind = 'service',
  });
  final String? serviceName,
      initialTrade,
      professionalName,
      initialAddress,
      professionalId,
      serviceId;
  final String professionalType, enquiryKind;
  @override
  State<RequestServiceScreen> createState() => _RequestForm();
}

class _RequestForm extends State<RequestServiceScreen> {
  late final title = TextEditingController(text: widget.serviceName);
  final description = TextEditingController(), budget = TextEditingController();
  late final address = TextEditingController(text: widget.initialAddress);
  final channels = <Channel>{}, media = <String>[];
  final key = GlobalKey<FormState>();
  late final candidates = demoCandidates();
  List<String> savedAddresses = [];
  String _accountId = 'demo_customer';
  @override
  void initState() {
    super.initState();
    restoreAddresses();
    restoreDraft();
    for (final controller in [title, description, address, budget]) {
      controller.addListener(saveDraft);
    }
  }

  String get draftKey {
    final target = widget.professionalId ?? 'open';
    return 'customer_requirement_draft:$_accountId:$target:${widget.enquiryKind}';
  }

  Future<void> restoreDraft() async {
    final account = await DemoSessionStore.load();
    if (account != null) _accountId = account.id;
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(draftKey);
    if (!mounted || raw == null) return;
    try {
      final value = jsonDecode(raw);
      if (value is! Map) return;
      setState(() {
        if (title.text.isEmpty) title.text = value['title'] as String? ?? '';
        description.text = value['description'] as String? ?? '';
        if (address.text.isEmpty) {
          address.text = value['address'] as String? ?? '';
        }
        budget.text = value['budget'] as String? ?? '';
        category = value['category'] as String?;
        sub = value['subcategory'] as String? ?? sub;
        final savedType = value['type'] as String?;
        type = savedType == null
            ? null
            : ProviderChoice.values
                  .where((item) => item.name == savedType)
                  .firstOrNull;
        consent = value['consent'] == true;
        commercial = value['commercial'] == true;
        urgent = value['urgent'] == true;
        media
          ..clear()
          ..addAll((value['media'] as List?)?.whereType<String>() ?? const []);
        final savedWhen = DateTime.tryParse(value['when'] as String? ?? '');
        if (savedWhen != null && savedWhen.isAfter(DateTime.now())) {
          when = savedWhen;
        }
      });
    } on Object {
      await preferences.remove(draftKey);
    }
  }

  Future<void> saveDraft() async {
    if (!mounted) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      draftKey,
      jsonEncode({
        'title': title.text,
        'description': description.text,
        'address': address.text,
        'budget': budget.text,
        'category': category,
        'subcategory': sub,
        'type': type?.name,
        'consent': consent,
        'commercial': commercial,
        'urgent': urgent,
        'when': when.toIso8601String(),
        'media': media,
      }),
    );
  }

  Future<void> restoreAddresses() async {
    final a = await DemoSessionStore.load();
    if (a == null) return;
    await DemoProfileStore.load(a);
    if (!mounted) return;
    setState(() {
      savedAddresses = DemoProfileStore.details(a).addresses;
      if (address.text.isEmpty && savedAddresses.isNotEmpty) {
        address.text = savedAddresses.first;
      }
    });
  }

  String? category, area, error;
  String sub = 'Inspection';
  ProviderChoice? type;
  DateTime when = DateTime.now().add(const Duration(days: 1));
  int step = 0;
  bool consent = false, commercial = false, urgent = false, busy = false;
  bool get direct => widget.professionalId != null;
  String t(String en, String hi) => marketText(context, en, hi);
  @override
  void dispose() {
    for (final c in [title, description, address, budget]) {
      c.removeListener(saveDraft);
      c.dispose();
    }
    super.dispose();
  }

  Future<void> next() async {
    if (busy || !key.currentState!.validate()) return;
    if (step == 0 && type == null) {
      setState(
        () =>
            error = t('Select a professional type.', 'पेशेवर का प्रकार चुनें।'),
      );
      return;
    }
    if (step < 2) {
      setState(() {
        step++;
        error = null;
      });
      return;
    }
    if (channels.isEmpty || !consent) {
      setState(
        () => error = t(
          'Choose at least one channel and give consent.',
          'कम से कम एक माध्यम चुनें और सहमति दें।',
        ),
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final s = await MarketplaceStore.current();
      if (!mounted) return;
      if (s == null) {
        setState(
          () => error = t(
            'Sign in with a demo customer account to submit.',
            'जमा करने के लिए डेमो ग्राहक खाते से लॉग इन करें।',
          ),
        );
        return;
      }
      final r = await s.submit(
        RequirementInput(
          title: title.text.trim(),
          description: description.text.trim(),
          category: category!,
          subcategory: sub,
          area: area!,
          address: address.text.trim(),
          when: when,
          type: type!,
          channels: channels,
          consent: consent,
          directId: widget.professionalId,
          serviceId: widget.serviceId,
          kind: widget.enquiryKind,
          urgent: urgent,
          commercial: commercial,
          budget: double.tryParse(budget.text),
          media: media,
        ),
      );
      if (!mounted) return;
      await (await SharedPreferences.getInstance()).remove(draftKey);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MarketTracking(r.id)),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => error = t(
            'Could not submit. Check the service, coverage area and preferred time.',
            'जमा नहीं हुआ। सेवा, क्षेत्र और समय जाँचें।',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(
    TextEditingController c,
    String label,
    int min, {
    int lines = 1,
  }) => TextFormField(
    controller: c,
    minLines: lines,
    maxLines: lines + 1,
    decoration: InputDecoration(labelText: label),
    validator: (v) => (v ?? '').trim().length < min
        ? t('Enter at least $min characters', 'कम से कम $min अक्षर लिखें')
        : null,
  );
  Widget select(
    String label,
    String value,
    List<String> values,
    ValueChanged<String> change, {
    String Function(String)? display,
  }) => DropdownButtonFormField<String>(
    key: ValueKey('$label:$value'),
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final v in values)
        DropdownMenuItem(value: v, child: Text(display?.call(v) ?? v)),
    ],
    onChanged: (v) {
      if (v != null) setState(() => change(v));
    },
  );
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text(t('Post Requirement', 'ज़रूरत पोस्ट करें'))),
    body: FutureBuilder<List<Candidate>>(
      future: candidates,
      builder: (c, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final pool = snap.data!;
        final target = pool
            .where((p) => p.id == widget.professionalId)
            .firstOrNull;
        if (direct && target == null) {
          return Center(
            child: Text(t('Professional unavailable', 'पेशेवर उपलब्ध नहीं है')),
          );
        }
        final trades =
            target?.trades ??
            {
              if (widget.initialTrade != null) widget.initialTrade!,
              ...pool.expand((p) => p.trades),
            }.toList();
        category ??=
            widget.initialTrade ??
            trades
                .where(
                  (v) =>
                      widget.serviceId?.contains(
                            ':${v.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-')}:',
                          ) ==
                          true ||
                      widget.serviceName == v,
                )
                .firstOrNull ??
            (trades.contains('Electrical') ? 'Electrical' : trades.first);
        if (!trades.contains(category)) category = trades.first;
        final contextArea =
            ServiceArea.resolve(widget.initialAddress)?.city ??
            widget.initialAddress;
        final areas = {
          ?area,
          for (final p in pool) p.area,
          if (contextArea != null && contextArea.isNotEmpty) contextArea,
        }.toList();
        area ??= contextArea?.isNotEmpty == true
            ? contextArea
            : target?.area ?? 'Pune';
        if (target != null) type = target.type;
        return SafeArea(
          child: Form(
            key: key,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LinearProgressIndicator(value: (step + 1) / 3),
                const SizedBox(height: 12),
                Text(
                  '${step + 1}/3 · ${[t('Service details', 'सेवा विवरण'), t('Location & timing', 'स्थान और समय'), t('Contact & consent', 'संपर्क और सहमति')][step]}',
                  style: Theme.of(c).textTheme.titleLarge,
                ),
                Text(
                  t(
                    'A local demo requirement. Nothing is sent outside this device.',
                    'स्थानीय डेमो ज़रूरत। इस डिवाइस के बाहर कुछ नहीं भेजा जाएगा।',
                  ),
                ),
                if (direct)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_pin),
                    title: Text(widget.professionalName ?? target!.name),
                    subtitle: Text(
                      widget.serviceName ??
                          t('Only this professional', 'केवल यह पेशेवर'),
                    ),
                  ),
                if (step == 0) ...[
                  select(
                    t('Service category', 'सेवा श्रेणी'),
                    category!,
                    trades,
                    (v) => category = v,
                    display: (v) =>
                        publicTrade(v)
                            .text(Localizations.localeOf(c).languageCode),
                  ),
                  select(
                    t('Subcategory', 'उपश्रेणी'),
                    sub,
                    ['Inspection', 'Repair', 'Maintenance'],
                    (v) => sub = v,
                    display: (v) => switch (v) {
                      'Inspection' => t(v, 'जाँच'),
                      'Repair' => t(v, 'मरम्मत'),
                      _ => t(v, 'रखरखाव'),
                    },
                  ),
                  field(title, t('Requirement title', 'ज़रूरत का शीर्षक'), 3),
                  field(
                    description,
                    t(
                      'Describe the problem (omit personal contact details)',
                      'समस्या बताएँ (निजी संपर्क विवरण न लिखें)',
                    ),
                    10,
                    lines: 3,
                  ),
                  if (!direct) ...[
                    Text(t('Preferred professional type', 'पेशेवर का प्रकार')),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final v in ProviderChoice.values)
                          ChoiceChip(
                            label: Text(switch (v) {
                              ProviderChoice.individual => t(
                                'Individual Technician',
                                'स्वतंत्र तकनीशियन',
                              ),
                              ProviderChoice.company => t(
                                'Service Company',
                                'सेवा कंपनी',
                              ),
                              ProviderChoice.both => t('Both', 'दोनों'),
                            }),
                            selected: type == v,
                            onSelected: (_) {
                              setState(() => type = v);
                              saveDraft();
                            },
                          ),
                      ],
                    ),
                  ],
                  Wrap(
                    children: [
                      for (final m in ['photo', 'video'])
                        TextButton.icon(
                          onPressed: () async {
                            try {
                              final picker = ImagePicker();
                              final file = m == 'photo'
                                  ? await picker.pickImage(
                                      source: ImageSource.gallery,
                                    )
                                  : await picker.pickVideo(
                                      source: ImageSource.gallery,
                                    );
                              if (file != null && mounted) {
                                setState(() => media.add('$m:${file.path}'));
                                saveDraft();
                              }
                            } catch (_) {
                              if (mounted) {
                                setState(
                                  () => error = t(
                                    'Could not attach this file.',
                                    'यह फ़ाइल संलग्न नहीं हुई।',
                                  ),
                                );
                              }
                            }
                          },
                          icon: Icon(
                            m == 'photo' ? Icons.photo : Icons.videocam,
                          ),
                          label: Text(
                            m == 'photo'
                                ? t('Attach photo', 'फ़ोटो जोड़ें')
                                : t('Attach video', 'वीडियो जोड़ें'),
                          ),
                        ),
                    ],
                  ),
                  if (media.isNotEmpty)
                    Text(
                      '${t('Local attachments', 'स्थानीय संलग्नक')}: ${media.length}',
                    ),
                ],
                if (step == 1) ...[
                  select(
                    t('Service area (demo)', 'सेवा क्षेत्र (डेमो)'),
                    area!,
                    areas,
                    (v) => area = v,
                  ),
                  field(address, t('Service address', 'सेवा पता'), 3),
                  if (savedAddresses.isNotEmpty)
                    PopupMenuButton<String>(
                      onSelected: (v) => setState(() {
                        address.text = v;
                        area = ServiceArea.resolve(v)?.city ?? v;
                      }),
                      itemBuilder: (_) => [
                        for (final v in savedAddresses)
                          PopupMenuItem(value: v, child: Text(v)),
                      ],
                      child: ListTile(
                        leading: const Icon(Icons.bookmark_outline),
                        title: Text(
                          t('Choose saved address', 'सहेजा पता चुनें'),
                        ),
                      ),
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      t('Preferred date and time', 'पसंदीदा दिन और समय'),
                    ),
                    subtitle: Text(
                      '${MaterialLocalizations.of(c).formatMediumDate(when)} · ${TimeOfDay.fromDateTime(when).format(c)}',
                    ),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () async {
                      final now = DateTime.now();
                      final day = await showDatePicker(
                        context: c,
                        firstDate: DateUtils.dateOnly(now),
                        lastDate: now.add(const Duration(days: 365)),
                        initialDate: when,
                      );
                      if (day == null || !c.mounted) return;
                      final tm = await showTimePicker(
                        context: c,
                        initialTime: TimeOfDay.fromDateTime(when),
                      );
                      if (tm != null && mounted) {
                        setState(
                          () => when = DateTime(
                            day.year,
                            day.month,
                            day.day,
                            tm.hour,
                            tm.minute,
                          ),
                        );
                        saveDraft();
                      }
                    },
                  ),
                  SwitchListTile(
                    title: Text(t('Urgent service', 'अत्यावश्यक सेवा')),
                    value: urgent,
                    onChanged: (v) {
                      setState(() => urgent = v);
                      saveDraft();
                    },
                  ),
                  SwitchListTile(
                    title: Text(
                      commercial
                          ? t('Commercial', 'व्यावसायिक')
                          : t('Residential', 'आवासीय'),
                    ),
                    value: commercial,
                    onChanged: (v) {
                      setState(() => commercial = v);
                      saveDraft();
                    },
                  ),
                  TextFormField(
                    controller: budget,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: t(
                        'Budget in ₹ (optional)',
                        'बजट ₹ में (वैकल्पिक)',
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return null;
                      final n = double.tryParse(v);
                      return n == null || !n.isFinite || n < 0
                          ? t('Enter a valid amount', 'सही राशि लिखें')
                          : null;
                    },
                  ),
                ],
                if (step == 2) ...[
                  Text(title.text, style: Theme.of(c).textTheme.titleMedium),
                  Text('$category · $area'),
                  Text(
                    '${address.text}\n${MaterialLocalizations.of(c).formatMediumDate(when)} · ${TimeOfDay.fromDateTime(when).format(c)}',
                  ),
                  Text(description.text),
                  for (final ch in Channel.values)
                    CheckboxListTile(
                      title: Text(channelText(c, ch)),
                      value: channels.contains(ch),
                      onChanged: (v) {
                        setState(
                          () => v == true
                              ? channels.add(ch)
                              : channels.remove(ch),
                        );
                        saveDraft();
                      },
                    ),
                  CheckboxListTile(
                    value: consent,
                    onChanged: (v) {
                      setState(() => consent = v ?? false);
                      saveDraft();
                    },
                    title: Text(
                      t(
                        'I allow only the accepting professional to contact me through my selected channels.',
                        'मैं केवल स्वीकार करने वाले पेशेवर को चुने हुए माध्यमों से संपर्क करने की अनुमति देता/देती हूँ।',
                      ),
                    ),
                  ),
                ],
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(color: Theme.of(c).colorScheme.error),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: busy ? null : next,
                  child: Text(
                    step == 2
                        ? t('Submit requirement', 'ज़रूरत जमा करें')
                        : t('Continue', 'आगे बढ़ें'),
                  ),
                ),
                if (step > 0)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            step--;
                            error = null;
                          }),
                    child: Text(t('Back', 'पीछे')),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
