import 'dart:async';

import 'package:flutter/material.dart';

import '../data/marketplace_store.dart';
import 'booking_workspace.dart';

String marketText(BuildContext c, String en, String hi) =>
    Localizations.localeOf(c).languageCode == 'hi' ? hi : en;
String stateText(BuildContext c, MarketState s) {
  const labels = [
    ('Draft', 'ड्राफ़्ट'),
    ('Submitted', 'जमा हुआ'),
    ('Finding professionals', 'पेशेवर की तलाश'),
    ('Awaiting professional response', 'पेशेवर के जवाब की प्रतीक्षा'),
    ('Professional matched', 'पेशेवर मिला'),
    ('Awaiting quotation or confirmation', 'कोटेशन या पुष्टि की प्रतीक्षा'),
    ('Booking confirmed', 'बुकिंग की पुष्टि'),
    ('Work scheduled', 'काम का समय तय'),
    ('Work in progress', 'काम चल रहा है'),
    ('Work completed', 'काम पूरा हुआ'),
    ('Cancelled', 'रद्द'),
    ('No professional available', 'कोई पेशेवर उपलब्ध नहीं'),
  ];
  final v = labels[s.index];
  return marketText(c, v.$1, v.$2);
}

String channelText(BuildContext c, Channel e) => switch (e) {
  Channel.phone => marketText(c, 'Phone call', 'फ़ोन कॉल'),
  Channel.message => marketText(c, 'In-app message', 'ऐप में संदेश'),
  Channel.email => marketText(c, 'Email', 'ईमेल'),
};
String contactText(BuildContext c, String id, Set<Channel> channels) => [
  if (channels.contains(Channel.email)) '$id@example.invalid',
  if (channels.contains(Channel.phone))
    '+1 202-555-01${(id.codeUnits.fold(0, (a, b) => a + b) % 100).toString().padLeft(2, '0')}',
  if (channels.contains(Channel.message))
    marketText(
      c,
      'In-app messaging permitted (demo)',
      'ऐप में संदेश की अनुमति (डेमो)',
    ),
].join('\n');

class MarketRecords extends StatefulWidget {
  const MarketRecords({super.key, required this.builder});
  final Widget Function(BuildContext, MarketplaceStore?, List<Requirement>)
  builder;
  @override
  State<MarketRecords> createState() => _RecordsState();
}

class _RecordsState extends State<MarketRecords> {
  MarketplaceStore? store;
  List<Requirement> rows = [];
  Timer? expiry;
  int version = 0;
  bool loading = true, failed = false;
  @override
  void initState() {
    super.initState();
    MarketplaceStore.changes.addListener(load);
    load();
  }

  Future<void> load() async {
    final v = ++version;
    MarketplaceStore? s;
    List<Requirement> r = [];
    bool error = false;
    try {
      s = await MarketplaceStore.current();
      r = await s?.list() ?? [];
    } catch (_) {
      s = null;
      error = true;
    }
    if (!mounted || v != version) return;
    expiry?.cancel();
    final deadlines = [
      for (final job in r) ...[
        if (job.deadline != null) job.deadline!,
        if (job.state == MarketState.quotation)
          if (job.latest(JobAction.issueQuote) case final q?)
            DateTime.parse(q['expires']),
      ],
    ].where((d) => d.isAfter(DateTime.now())).toList()..sort();
    if (deadlines.isNotEmpty) {
      expiry = Timer(deadlines.first.difference(DateTime.now()), load);
    }
    setState(() {
      store = s;
      rows = r;
      loading = false;
      failed = error;
    });
  }

  @override
  void dispose() {
    MarketplaceStore.changes.removeListener(load);
    expiry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => failed
      ? Center(
          child: TextButton.icon(
            onPressed: load,
            icon: const Icon(Icons.refresh),
            label: Text(
              marketText(
                c,
                'Could not load. Retry',
                'लोड नहीं हुआ। फिर प्रयास करें',
              ),
            ),
          ),
        )
      : loading
      ? const Center(child: CircularProgressIndicator())
      : widget.builder(c, store, rows);
}

class ProtectedContact extends StatelessWidget {
  const ProtectedContact({
    super.key,
    required this.provider,
    required this.guest,
    required this.onPost,
  });
  final String provider;
  final bool guest;
  final VoidCallback onPost;
  @override
  Widget build(BuildContext c) => MarketRecords(
    builder: (c, s, rows) {
      final grants = guest
          ? <Channel>{}
          : {for (final r in rows) ...r.providerChannels(provider)};
      return Card(
        child: ListTile(
          leading: Icon(grants.isEmpty ? Icons.lock_outline : Icons.lock_open),
          title: Text(
            grants.isEmpty
                ? marketText(c, 'Contact locked', 'संपर्क लॉक है')
                : marketText(c, 'Authorized demo contact', 'अनुमत डेमो संपर्क'),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                grants.isEmpty
                    ? marketText(
                        c,
                        'Post a requirement for this professional to unlock contact.',
                        'संपर्क देखने के लिए इस पेशेवर को अपनी ज़रूरत भेजें।',
                      )
                    : contactText(c, provider, grants),
              ),
              TextButton(
                onPressed: onPost,
                child: Text(
                  marketText(c, 'Post Requirement', 'ज़रूरत पोस्ट करें'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class MarketTracking extends StatelessWidget {
  const MarketTracking(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: Text(marketText(c, 'Requirement timeline', 'ज़रूरत की प्रगति')),
    ),
    body: MarketRecords(
      builder: (c, s, rows) {
        final r = rows.where((e) => e.id == id).firstOrNull;
        if (r == null || s == null) {
          return Center(
            child: Text(
              marketText(
                c,
                'This requirement is unavailable.',
                'यह ज़रूरत उपलब्ध नहीं है।',
              ),
            ),
          );
        }
        String t(String en, String hi) => marketText(c, en, hi);
        final p = s.candidate(r.offered);
        Future<void> act(Future<Requirement> Function() fn) async {
          try {
            await fn();
          } catch (_) {
            if (c.mounted) {
              ScaffoldMessenger.of(c).showSnackBar(
                SnackBar(
                  content: Text(
                    t(
                      'This action is no longer available.',
                      'यह कार्रवाई अब उपलब्ध नहीं है।',
                    ),
                  ),
                ),
              );
            }
          }
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(r.input.title, style: Theme.of(c).textTheme.titleLarge),
            Text('$id · ${t('Local demo', 'स्थानीय डेमो')}'),
            const Divider(),
            Text(
              stateText(c, r.state),
              style: Theme.of(c).textTheme.titleMedium,
            ),
            if (r.grant != null)
              Card(
                child: ListTile(
                  title: Text(s.candidate(r.grant)?.name ?? r.grant!),
                  subtitle: Text(
                    contactText(c, r.grant!, r.providerChannels(r.grant!)),
                  ),
                ),
              ),
            BookingPanel(r, s),
            for (final e in r.history)
              if (MarketState.values.any((v) => v.name == e['code']))
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(
                    stateText(c, MarketState.values.byName(e['code'])),
                  ),
                  subtitle: Text(
                    TimeOfDay.fromDateTime(DateTime.parse(e['at'])).format(c),
                  ),
                ),
            if (r.matchedId != null &&
                r.customerChannels(r.matchedId!).isNotEmpty)
              ExpansionTile(
                title: Text(
                  t(
                    'What the matched professional can see',
                    'चुना हुआ पेशेवर क्या देख सकता है',
                  ),
                ),
                children: [
                  ListTile(
                    title: Text(
                      t('Fictional customer contact', 'काल्पनिक ग्राहक संपर्क'),
                    ),
                    subtitle: Text(
                      contactText(
                        c,
                        'sample-customer',
                        r.customerChannels(r.matchedId!),
                      ),
                    ),
                  ),
                ],
              ),
            if (p != null)
              ExpansionTile(
                title: Text(
                  t('Simulate professional response', 'पेशेवर का जवाब आज़माएँ'),
                ),
                subtitle: Text(
                  t(
                    'Local offer preview only',
                    'केवल स्थानीय प्रस्ताव का पूर्वावलोकन',
                  ),
                ),
                children: [
                  ListTile(
                    title: Text('${p.name} · ${r.input.category}'),
                    subtitle: Text(
                      '${r.previewDescription ?? t('Description withheld for privacy', 'गोपनीयता हेतु विवरण छिपाया गया')}\n${r.input.area} · ~${p.km} km\n${MaterialLocalizations.of(c).formatMediumDate(r.input.when)} · ${TimeOfDay.fromDateTime(r.input.when).format(c)} · ${r.input.urgent ? t('Urgent', 'अत्यावश्यक') : t('Standard', 'सामान्य')}\n${t('Demo attachments', 'डेमो संलग्नक')}: ${r.input.media.length}\n${t('Respond by', 'जवाब देने का समय')}: ${TimeOfDay.fromDateTime(r.deadline!).format(c)}',
                    ),
                  ),
                  Wrap(
                    children: [
                      for (final a in LeadAction.values)
                        TextButton(
                          onPressed: () =>
                              act(() => s.respond(id, p.id, r.deadline!, a)),
                          child: Text(switch (a) {
                            LeadAction.accept => t('Accept', 'स्वीकार करें'),
                            LeadAction.decline => t('Decline', 'अस्वीकार करें'),
                            LeadAction.timeout => t(
                              'Simulate timeout',
                              'समय समाप्त करें',
                            ),
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            if (r.state == MarketState.unmatched) ...[
              Text(
                t(
                  'You can post again with different preferences. Your requirement was not booked.',
                  'आप बदली प्राथमिकताओं के साथ फिर पोस्ट कर सकते हैं। बुकिंग नहीं हुई है।',
                ),
              ),
              if (r.retries < s.policy.retries)
                Wrap(
                  children: [
                    TextButton(
                      onPressed: () => act(() => s.retry(id)),
                      child: Text(t('Retry', 'फिर प्रयास करें')),
                    ),
                    if (r.input.directId == null)
                      TextButton(
                        onPressed: () => act(() => s.retry(id, expand: true)),
                        child: Text(
                          t('Expand search area', 'खोज क्षेत्र बढ़ाएँ'),
                        ),
                      ),
                  ],
                ),
            ],
            if (![
              MarketState.cancelled,
              MarketState.completed,
              MarketState.working,
            ].contains(r.state))
              OutlinedButton(
                onPressed: () async {
                  if (await confirmDecision(
                    c,
                    t('Cancel requirement?', 'ज़रूरत रद्द करें?'),
                    t(
                      'Offers and contact access for this requirement will close.',
                      'इस ज़रूरत के प्रस्ताव और संपर्क की अनुमति समाप्त हो जाएगी।',
                    ),
                  )) {
                    await act(() => s.cancel(id));
                  }
                },
                child: Text(t('Cancel requirement', 'ज़रूरत रद्द करें')),
              ),
          ],
        );
      },
    ),
  );
}
