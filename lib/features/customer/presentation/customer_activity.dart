import 'package:flutter/material.dart';

import '../data/marketplace_store.dart';
import 'marketplace_tracking.dart';
import 'service_review_screen.dart';
import 'booking_workspace.dart';

enum ActivityView { history, documents, inbox, notifications }

class CustomerActivity extends StatelessWidget {
  const CustomerActivity(
    this.view, {
    super.key,
    this.provider,
    this.notificationsEnabled = true,
  });
  final bool notificationsEnabled;
  final ActivityView view;
  final String? provider;
  @override
  Widget build(BuildContext c) {
    String t(String en, String hi) => marketText(c, en, hi);
    final (title, icon, empty) = switch (view) {
      ActivityView.history => (
        t('Service history', 'सेवा इतिहास'),
        Icons.history,
        t(
          'Completed and cancelled services appear here.',
          'पूरी और रद्द की गई सेवाएँ यहाँ दिखेंगी।',
        ),
      ),
      ActivityView.documents => (
        t('Invoices & receipts', 'चालान और रसीदें'),
        Icons.receipt_long,
        t(
          'Invoices appear after you acknowledge completed work.',
          'काम पूरा होने की पुष्टि के बाद चालान दिखेगा।',
        ),
      ),
      ActivityView.inbox => (
        t('Messages', 'संदेश'),
        Icons.chat_outlined,
        t(
          'Choose in-app messaging on a requirement. Its conversation opens after a match.',
          'ज़रूरत के लिए ऐप में संदेश चुनें। पेशेवर मिलने पर बातचीत खुलेगी।',
        ),
      ),
      ActivityView.notifications => (
        t('Service updates', 'सेवा सूचनाएँ'),
        Icons.notifications_none,
        t(
          'Updates for your requirements will appear here.',
          'आपकी ज़रूरतों की सूचनाएँ यहाँ दिखेंगी।',
        ),
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: MarketRecords(
        builder: (c, s, all) {
          final rows =
              all
                  .where(
                    (r) => switch (view) {
                      ActivityView.history => [
                        MarketState.completed,
                        MarketState.cancelled,
                      ].contains(r.state),
                      ActivityView.documents => r.invoiceId != null,
                      ActivityView.inbox =>
                        r.canMessage &&
                            (provider == null || r.matchedId == provider),
                      ActivityView.notifications => true,
                    },
                  )
                  .toList()
                ..sort(
                  (a, b) =>
                      b.history.last['at'].compareTo(a.history.last['at'])
                          as int,
                );
          if (view == ActivityView.notifications && !notificationsEnabled) {
            return Center(
              child: Text(
                t('Service notifications are off.', 'सेवा सूचनाएँ बंद हैं।'),
              ),
            );
          }
          if (rows.isEmpty || s == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(empty, textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (c, i) {
              final r = rows[i];
              final name = s.candidate(r.matchedId)?.name ?? '';
              final update = r.history.reversed
                  .map(
                    (e) =>
                        JobAction.values
                            .where((a) => a.name == e['code'])
                            .firstOrNull ??
                        MarketState.values
                            .where((v) => v.name == e['code'])
                            .firstOrNull,
                  )
                  .nonNulls
                  .firstOrNull;
              return ListTile(
                leading: Icon(
                  view == ActivityView.notifications &&
                          r.readCount < r.history.length
                      ? Icons.notifications_active
                      : icon,
                ),
                title: Text(r.input.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(switch (view) {
                      ActivityView.inbox =>
                        '$name · ${r.latest(JobAction.message)?['text'] ?? t('Start conversation', 'बातचीत शुरू करें')}',
                      ActivityView.documents =>
                        '${r.invoiceId} · ${money(c, r.totalPaise)}',
                      ActivityView.notifications =>
                        update is JobAction
                            ? '${t('Local update', 'स्थानीय अपडेट')}: ${actionLabel(c, update)}'
                            : stateText(c, r.state),
                      _ => '$name · ${stateText(c, r.state)}',
                    }),
                    if ((view == ActivityView.history && r.confirmedService) ||
                        (view == ActivityView.notifications && r.pendingReview))
                      ReviewAction(r),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  if (view == ActivityView.notifications) {
                    await s.markRead(r);
                    if (!c.mounted) return;
                  }
                  await Navigator.push(
                    c,
                    MaterialPageRoute(
                      builder: (_) => view == ActivityView.inbox
                          ? JobThread(r.id)
                          : MarketTracking(r.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class JobThread extends StatelessWidget {
  const JobThread(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: Text(marketText(c, 'Job conversation', 'सेवा संबंधी बातचीत')),
    ),
    body: MarketRecords(
      builder: (c, s, rows) {
        final r = rows.where((e) => e.id == id && e.canMessage).firstOrNull;
        if (r == null || s == null) {
          return Center(
            child: Text(
              marketText(c, 'Messaging unavailable', 'संदेश उपलब्ध नहीं हैं'),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              s.candidate(r.matchedId)?.name ?? '',
              style: Theme.of(c).textTheme.titleLarge,
            ),
            Text('${r.input.title} · ${r.id}'),
            const Divider(),
            for (final m in r.history.where(
              (e) => [
                JobAction.message.name,
                JobAction.demoReply.name,
              ].contains(e['code']),
            ))
              Card(
                child: ListTile(
                  title: Text(m['text']),
                  subtitle: Text(
                    '${m['code'] == JobAction.message.name ? marketText(c, 'You', 'आप') : marketText(c, 'Professional · demo', 'पेशेवर · डेमो')} · ${dateLabel(c, m['at'])}',
                  ),
                ),
              ),
            FilledButton.icon(
              onPressed: () => BookingPanel(r, s).act(c, JobAction.message),
              icon: const Icon(Icons.edit_outlined),
              label: Text(actionLabel(c, JobAction.message)),
            ),
            if (r.actions(DateTime.now()).contains(JobAction.demoReply))
              TextButton(
                onPressed: () => BookingPanel(r, s).act(c, JobAction.demoReply),
                child: Text(actionLabel(c, JobAction.demoReply)),
              ),
          ],
        );
      },
    ),
  );
}
