import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../operations/data/document_pdf_service.dart';
import '../data/marketplace_store.dart';
import 'marketplace_tracking.dart';
import 'request_service_screen.dart';
import 'customer_activity.dart';
import 'service_review_screen.dart';

String actionLabel(BuildContext c, JobAction a) {
  final (en, hi) = switch (a) {
    JobAction.resolveComplaint => (
      'Simulate complaint response',
      'शिकायत का डेमो जवाब',
    ),
    JobAction.resolveWarranty => (
      'Record demo warranty outcome',
      'डेमो वारंटी परिणाम दर्ज करें',
    ),
    JobAction.activateAmc => (
      'Accept demo maintenance plan',
      'डेमो रखरखाव योजना स्वीकार करें',
    ),
    JobAction.demoReply => (
      'Simulate professional reply',
      'पेशेवर का डेमो जवाब',
    ),
    JobAction.issueQuote => (
      'Simulate incoming quote',
      'डेमो कोटेशन प्राप्त करें',
    ),
    JobAction.acceptQuote => ('Accept quotation', 'कोटेशन स्वीकार करें'),
    JobAction.rejectQuote => ('Decline quotation', 'कोटेशन अस्वीकार करें'),
    JobAction.confirmBooking => ('Confirm booking', 'बुकिंग की पुष्टि करें'),
    JobAction.proposeSlot => ('Choose or change slot', 'समय चुनें या बदलें'),
    JobAction.agreeSlot => ('Simulate slot approval', 'डेमो समय स्वीकृत करें'),
    JobAction.startWork => ('Simulate work starting', 'डेमो काम शुरू करें'),
    JobAction.workReport => (
      'Simulate work report',
      'डेमो कार्य रिपोर्ट जोड़ें',
    ),
    JobAction.completeWork => (
      'Acknowledge completion',
      'काम पूरा होने की पुष्टि करें',
    ),
    JobAction.startPayment => ('Try demo payment', 'डेमो भुगतान आज़माएँ'),
    JobAction.failPayment => ('Simulate failure', 'डेमो विफलता'),
    JobAction.settlePayment => ('Simulate settlement', 'डेमो भुगतान सफल करें'),
    JobAction.review => ('Rate this service', 'सेवा की समीक्षा करें'),
    JobAction.warranty => (
      'Request warranty follow-up',
      'वारंटी सहायता माँगें',
    ),
    JobAction.amc => ('Request maintenance plan', 'रखरखाव योजना माँगें'),
    JobAction.message => ('Write a message', 'संदेश लिखें'),
    JobAction.complaint => ('Record a complaint', 'शिकायत दर्ज करें'),
  };
  return marketText(c, en, hi);
}

String dateLabel(BuildContext c, String iso) {
  final d = DateTime.parse(iso).toLocal();
  return '${MaterialLocalizations.of(c).formatMediumDate(d)} · ${TimeOfDay.fromDateTime(d).format(c)}';
}

String money(BuildContext c, int paise) => NumberFormat.currency(
  locale: Localizations.localeOf(c).languageCode == 'hi' ? 'hi_IN' : 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
).format(paise / 100);

Future<bool> confirmDecision(
  BuildContext c,
  String title,
  String detail,
) async =>
    await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(MaterialLocalizations.of(d).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(marketText(d, 'Confirm', 'पुष्टि करें')),
          ),
        ],
      ),
    ) ??
    false;

class BookingPanel extends StatelessWidget {
  const BookingPanel(this.r, this.store, {super.key});
  final Requirement r;
  final MarketplaceStore store;
  Future<void> act(BuildContext c, JobAction a) async {
    String t(String en, String hi) => marketText(c, en, hi);
    DateTime? slot;
    if ([
      JobAction.message,
      JobAction.demoReply,
      JobAction.complaint,
      JobAction.workReport,
      JobAction.resolveComplaint,
      JobAction.resolveWarranty,
    ].contains(a)) {
      await showDialog<void>(
        context: c,
        builder: (_) => _NoteDialog(
          a,
          (text, stars) => store.perform(r, a, text: text, stars: stars),
        ),
      );
      return;
    } else if (a == JobAction.proposeSlot) {
      final now = DateTime.now();
      final day = await showDatePicker(
        context: c,
        initialDate: now.add(const Duration(days: 1)),
        firstDate: now,
        lastDate: now.add(const Duration(days: 365)),
      );
      if (day == null || !c.mounted) return;
      final time = await showTimePicker(
        context: c,
        initialTime: const TimeOfDay(hour: 10, minute: 0),
      );
      if (time == null) return;
      slot = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    } else if ([
      JobAction.confirmBooking,
      JobAction.completeWork,
      JobAction.rejectQuote,
      JobAction.startPayment,
      JobAction.activateAmc,
    ].contains(a)) {
      if (!await confirmDecision(
        c,
        actionLabel(c, a),
        a == JobAction.activateAmc
            ? t(
                'Two preventive visits within one year with this professional. Demo plan only; no charge or automatic renewal.',
                'इस पेशेवर के साथ एक वर्ष में दो निवारक विज़िट। केवल डेमो; शुल्क या स्वतः नवीनीकरण नहीं।',
              )
            : '${r.input.title}\n${r.input.address}\n${money(c, r.totalPaise)} · ${t('Local simulation only', 'केवल स्थानीय डेमो')}',
      )) {
        return;
      }
    }
    try {
      await store.perform(r, a, slot: slot);
    } catch (_) {
      if (c.mounted) {
        ScaffoldMessenger.of(c).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'Could not save. Check the current status and try again.',
                'सहेजा नहीं गया। स्थिति जाँचकर फिर प्रयास करें।',
              ),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    String t(String en, String hi) => marketText(c, en, hi);
    final q = r.latest(JobAction.issueQuote),
        report = r.latest(JobAction.workReport);
    final allowed = r.actions(DateTime.now());
    final slot = r.proposedTime;
    final main = allowed.where(
      (a) => ![
        JobAction.review,
        JobAction.message,
        JobAction.demoReply,
        JobAction.complaint,
        JobAction.resolveComplaint,
      ].contains(a),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.confirmedService) ReviewAction(r),
        if (r.matchedId != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('Service workspace', 'सेवा विवरण'),
                    style: Theme.of(c).textTheme.titleLarge,
                  ),
                  Text(
                    '${store.candidate(r.matchedId)?.name ?? ''} · ${r.input.area}',
                  ),
                  if (q != null) ...[
                    const Divider(),
                    Text(
                      '${t('Quotation', 'कोटेशन')} #${q['revision']}   ${money(c, r.totalPaise)}',
                      style: Theme.of(c).textTheme.titleMedium,
                    ),
                    Text(
                      '${r.input.title}\n${t('Visit', 'विज़िट')}: ${money(c, q['visitPaise'])} · ${t('Labour', 'श्रम')}: ${money(c, q['labourPaise'])}',
                    ),
                    Text(
                      t(
                        'Ordinary demo quote. Parts excluded; no tax charged. Cancel before work starts.',
                        'साधारण डेमो कोटेशन। पुर्जे शामिल नहीं; कर नहीं। काम शुरू होने से पहले रद्द कर सकते हैं।',
                      ),
                    ),
                    Text(
                      '${t('Valid until', 'मान्य तिथि')}: ${dateLabel(c, q['expires'])}',
                    ),
                    if (r.lastOf({
                          JobAction.issueQuote,
                          JobAction.acceptQuote,
                          JobAction.rejectQuote,
                        }) ==
                        JobAction.rejectQuote)
                      Text(t('Quotation declined', 'कोटेशन अस्वीकृत')),
                    if (r.latest(JobAction.acceptQuote) != null &&
                        r.lastOf({
                              JobAction.issueQuote,
                              JobAction.acceptQuote,
                              JobAction.rejectQuote,
                            }) ==
                            JobAction.acceptQuote)
                      Text(t('Quotation accepted', 'कोटेशन स्वीकृत')),
                  ],
                  if (slot != null)
                    Text(
                      '${r.lastOf({JobAction.proposeSlot, JobAction.agreeSlot}) == JobAction.agreeSlot ? t('Agreed slot', 'स्वीकृत समय') : t('Proposed slot', 'प्रस्तावित समय')}: ${dateLabel(c, slot.toIso8601String())}',
                    ),
                  if (report != null)
                    Text(
                      '${t('Work report', 'कार्य रिपोर्ट')}: ${report['text']}',
                    ),
                  if (r.invoiceId != null) ...[
                    const Divider(),
                    Text('${t('Invoice', 'चालान')}: ${r.invoiceId}'),
                    Text(
                      '${t('Balance', 'शेष राशि')}: ${money(c, r.receiptId == null ? r.totalPaise : 0)}',
                    ),
                    Text(switch (r.lastOf({
                      JobAction.startPayment,
                      JobAction.failPayment,
                      JobAction.settlePayment,
                    })) {
                      JobAction.startPayment => t(
                        'Demo payment pending',
                        'डेमो भुगतान लंबित',
                      ),
                      JobAction.failPayment => t(
                        'Demo payment failed',
                        'डेमो भुगतान विफल',
                      ),
                      JobAction.settlePayment => t(
                        'Demo payment settled',
                        'डेमो भुगतान सफल',
                      ),
                      _ => t('Unpaid', 'भुगतान बकाया'),
                    }),
                    for (final receipt in [
                      false,
                      if (r.receiptId != null) true,
                    ])
                      TextButton.icon(
                        onPressed: () => Navigator.push(
                          c,
                          MaterialPageRoute(
                            builder: (_) => BookingDocument(
                              r,
                              receipt,
                              store.candidate(r.matchedId)?.name ?? '',
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.description_outlined),
                        label: Text(
                          receipt
                              ? t('Preview receipt', 'रसीद देखें')
                              : t('Preview invoice', 'चालान देखें'),
                        ),
                      ),
                  ],
                  for (final a in [JobAction.warranty, JobAction.amc])
                    if (r.latest(a) != null)
                      Text(
                        a == JobAction.warranty
                            ? t(
                                'Warranty follow-up requested locally',
                                'वारंटी सहायता स्थानीय रूप से दर्ज',
                              )
                            : t(
                                'Maintenance enquiry saved locally',
                                'रखरखाव पूछताछ स्थानीय रूप से दर्ज',
                              ),
                      ),
                  if (main.isNotEmpty) ...[
                    const Divider(),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final a in main)
                          OutlinedButton(
                            onPressed: () => act(c, a),
                            child: Text(actionLabel(c, a)),
                          ),
                      ],
                    ),
                  ],
                  if (r.latest(JobAction.resolveWarranty) case final outcome?)
                    Text(
                      '${t('Warranty outcome', 'वारंटी परिणाम')}: ${outcome['text']}',
                    ),
                  if (r.latest(JobAction.activateAmc) case final plan?)
                    Text(
                      '${t('Demo plan · two visits until', 'डेमो योजना · दो विज़िट उपलब्ध')}: ${dateLabel(c, plan['until'])}',
                    ),
                ],
              ),
            ),
          ),
        if (r.canMessage)
          ListTile(
            leading: const Icon(Icons.chat_outlined),
            title: Text(t('Job conversation', 'सेवा संबंधी बातचीत')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              c,
              MaterialPageRoute(builder: (_) => JobThread(r.id)),
            ),
          ),
        if (allowed.contains(JobAction.complaint))
          TextButton.icon(
            onPressed: () => act(c, JobAction.complaint),
            icon: const Icon(Icons.help_outline),
            label: Text(actionLabel(c, JobAction.complaint)),
          )
        else
          ListTile(
            title: Text(
              r.latest(JobAction.resolveComplaint) != null
                  ? t(
                      'Local complaint · response recorded',
                      'स्थानीय शिकायत · जवाब दर्ज',
                    )
                  : t(
                      'Local complaint · pending review',
                      'स्थानीय शिकायत · समीक्षा लंबित',
                    ),
            ),
            subtitle: Text(r.latest(JobAction.complaint)?['text'] ?? ''),
          ),
        if (allowed.contains(JobAction.resolveComplaint))
          TextButton(
            onPressed: () => act(c, JobAction.resolveComplaint),
            child: Text(actionLabel(c, JobAction.resolveComplaint)),
          ),
        if (r.latest(JobAction.resolveComplaint) case final response?)
          Text(response['text']),
        if ([MarketState.completed, MarketState.cancelled].contains(r.state))
          OutlinedButton(
            onPressed: () => Navigator.push(
              c,
              MaterialPageRoute(
                builder: (_) => RequestServiceScreen(
                  serviceName: r.input.category,
                  initialAddress: r.input.address,
                  professionalId: r.input.directId ?? r.matchedId,
                  professionalName: store
                      .candidate(r.input.directId ?? r.matchedId)
                      ?.name,
                ),
              ),
            ),
            child: Text(t('Request this service again', 'फिर से सेवा माँगें')),
          ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog(this.action, this.save);
  final Future<Requirement> Function(String, int) save;
  final JobAction action;
  @override
  State<_NoteDialog> createState() => _NoteState();
}

class _NoteState extends State<_NoteDialog> {
  String note = '';
  bool saving = false, failed = false;
  @override
  Widget build(BuildContext c) {
    final a = widget.action;
    final valid =
        note.trim().length >=
        ([JobAction.message, JobAction.demoReply].contains(a) ? 1 : 8);
    return AlertDialog(
      scrollable: true,
      title: Text(actionLabel(c, a)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            marketText(
              c,
              'Saved on this device only. No external delivery.',
              'केवल इस डिवाइस पर सहेजा जाएगा। कोई बाहरी डिलीवरी नहीं।',
            ),
          ),
          TextField(
            autofocus: true,
            maxLines: 3,
            maxLength: 2000,
            decoration: InputDecoration(
              labelText: marketText(c, 'Notes', 'विवरण'),
            ),
            onChanged: (v) => setState(() => note = v),
          ),
          if (failed)
            Text(
              marketText(
                c,
                'Save failed. Check the job status and retry.',
                'सहेजा नहीं गया। सेवा की स्थिति जाँचकर फिर प्रयास करें।',
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(MaterialLocalizations.of(c).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: valid && !saving
              ? () async {
                  setState(() => saving = true);
                  try {
                    await widget.save(note, 0);
                    if (c.mounted) Navigator.pop(c);
                  } catch (_) {
                    if (mounted) {
                      setState(() {
                        failed = true;
                        saving = false;
                      });
                    }
                  }
                }
              : null,
          child: Text(marketText(c, 'Save locally', 'स्थानीय रूप से सहेजें')),
        ),
      ],
    );
  }
}

class BookingDocument extends StatelessWidget {
  const BookingDocument(this.r, this.receipt, this.provider, {super.key});
  final Requirement r;
  final bool receipt;
  final String provider;
  @override
  Widget build(BuildContext c) {
    String t(String en, String hi) => marketText(c, en, hi);
    final title = receipt
        ? t('Demo receipt', 'डेमो रसीद')
        : t('Demo invoice', 'डेमो चालान');
    final number = receipt ? r.receiptId! : r.invoiceId!;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PdfPreview(
        pdfFileName: '$number.pdf',
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        build: (_) => DocumentPdfService.customerSummary(title, {
          'ID': number,
          t('Requirement', 'ज़रूरत'): r.id,
          t('Provider', 'पेशेवर'): provider,
          t('Service', 'सेवा'): r.input.title,
          t('Visit', 'विज़िट'): money(
            c,
            r.latest(JobAction.issueQuote)!['visitPaise'],
          ),
          t('Labour', 'श्रम'): money(
            c,
            r.latest(JobAction.issueQuote)!['labourPaise'],
          ),
          t('Total', 'कुल'): money(c, r.totalPaise),
          t('Date', 'दिनांक'): dateLabel(
            c,
            r.latest(
              receipt ? JobAction.settlePayment : JobAction.completeWork,
            )!['at'],
          ),
          if (receipt) t('Invoice', 'चालान'): r.invoiceId!,
        }, Localizations.localeOf(c).languageCode),
      ),
    );
  }
}
