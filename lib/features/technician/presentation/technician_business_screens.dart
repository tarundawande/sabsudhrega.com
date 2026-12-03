import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../customer/data/marketplace_store.dart';
import '../../customer/domain/service_review.dart';
import '../../customer/domain/public_profile_models.dart';
import '../data/technician_marketplace_repository.dart';
import '../data/technician_membership_repository.dart';
import '../data/technician_expense_repository.dart';
import '../domain/technician_marketplace_models.dart';

String _businessText(BuildContext context, String en, String hi) =>
    Localizations.localeOf(context).languageCode == 'hi' ? hi : en;

class TechnicianFinancialScreen extends StatelessWidget {
  const TechnicianFinancialScreen({super.key, required this.identity});
  final TechnicianIdentity identity;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        _businessText(context, 'Earnings & payouts', 'कमाई और भुगतान'),
      ),
    ),
    body: FutureBuilder<List<MarketplaceTechnicianJob>>(
      future: DemoTechnicianMarketplaceRepository(identity: identity).jobs(),
      builder: (context, snapshot) {
        final jobs = snapshot.data ?? const <MarketplaceTechnicianJob>[];
        final invoiced = jobs.fold<int>(
          0,
          (sum, job) => sum + job.requirement.totalPaise,
        );
        final received = jobs
            .where((job) => job.requirement.receiptId != null)
            .fold<int>(0, (sum, job) => sum + job.requirement.totalPaise);
        final pending = invoiced - received;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _DemoBusinessNotice(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _MoneyTile('Invoiced', invoiced)),
                const SizedBox(width: 8),
                Expanded(child: _MoneyTile('Received', received)),
                const SizedBox(width: 8),
                Expanded(child: _MoneyTile('Outstanding', pending)),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              _businessText(
                context,
                'Job-linked payment history',
                'कार्य से जुड़े भुगतान',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final job in jobs)
              Card(
                child: ListTile(
                  title: Text(job.requirement.input.title),
                  subtitle: Text(
                    '${job.requirement.invoiceId ?? 'No invoice'} · ${job.requirement.receiptId ?? 'Outstanding'}',
                  ),
                  trailing: Text(_money(job.requirement.totalPaise)),
                ),
              ),
            if (jobs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No job-linked financial records yet.'),
              ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TechnicianBankSummaryScreen(),
                ),
              ),
              icon: const Icon(Icons.account_balance_outlined),
              label: Text(
                _businessText(
                  context,
                  'Manage bank account',
                  'बैंक खाता प्रबंधित करें',
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TechnicianExpensesScreen(identity: identity),
                ),
              ),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(
                _businessText(context, 'Track expenses', 'खर्च दर्ज करें'),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class TechnicianExpensesScreen extends StatefulWidget {
  const TechnicianExpensesScreen({super.key, required this.identity});
  final TechnicianIdentity identity;

  @override
  State<TechnicianExpensesScreen> createState() =>
      _TechnicianExpensesScreenState();
}

class _TechnicianExpensesScreenState extends State<TechnicianExpensesScreen> {
  final _repository = const TechnicianExpenseRepository();
  late Future<List<TechnicianExpense>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.list(widget.identity.accountId);
  }

  void _refresh() =>
      setState(() => _future = _repository.list(widget.identity.accountId));

  Future<void> _add() async {
    final title = TextEditingController();
    final amount = TextEditingController();
    final note = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add demo expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Expense title'),
            ),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
            ),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final rupees = int.tryParse(amount.text.trim());
              if (title.text.trim().isEmpty || rupees == null || rupees <= 0) {
                return;
              }
              await _repository.save(
                widget.identity.accountId,
                TechnicianExpense(
                  id: 'expense-${DateTime.now().microsecondsSinceEpoch}',
                  title: title.text.trim(),
                  amountPaise: rupees * 100,
                  date: DateTime.now().toIso8601String().split('T').first,
                  note: note.text.trim(),
                ),
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    title.dispose();
    amount.dispose();
    note.dispose();
    if (saved == true && mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_businessText(context, 'Expenses', 'खर्च')),
      actions: [IconButton(onPressed: _add, icon: const Icon(Icons.add))],
    ),
    body: FutureBuilder<List<TechnicianExpense>>(
      future: _future,
      builder: (context, snapshot) {
        final expenses = snapshot.data ?? const <TechnicianExpense>[];
        final total = expenses.fold<int>(
          0,
          (sum, expense) => sum + expense.amountPaise,
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _DemoBusinessNotice(),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('Recorded demo expenses'),
                trailing: Text(_money(total)),
              ),
            ),
            for (final expense in expenses)
              Card(
                child: ListTile(
                  title: Text(expense.title),
                  subtitle: Text(
                    '${expense.date}${expense.note.isEmpty ? '' : ' · ${expense.note}'}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_money(expense.amountPaise)),
                      IconButton(
                        onPressed: () async {
                          await _repository.delete(
                            widget.identity.accountId,
                            expense.id,
                          );
                          if (mounted) _refresh();
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              ),
            if (expenses.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No expenses recorded yet.'),
              ),
          ],
        );
      },
    ),
  );
}

class TechnicianSubscriptionScreen extends StatefulWidget {
  const TechnicianSubscriptionScreen({super.key, required this.identity});
  final TechnicianIdentity identity;
  @override
  State<TechnicianSubscriptionScreen> createState() =>
      _TechnicianSubscriptionScreenState();
}

class _TechnicianSubscriptionScreenState
    extends State<TechnicianSubscriptionScreen> {
  String plan = 'paid-demo';
  TechnicianMembershipState? state;
  final _membershipRepository = const TechnicianMembershipRepository();
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final loaded = await _membershipRepository.load(widget.identity.accountId);
    if (mounted) {
      setState(() {
        plan =
            p.getString('technician_plan:${widget.identity.accountId}') ??
            'free';
        state = loaded;
      });
    }
  }

  Future<void> _choose(String value) async {
    await _membershipRepository.save(
      widget.identity.accountId,
      value == 'paid-demo'
          ? TechnicianMembership.paid
          : TechnicianMembership.free,
    );
    final loaded = await _membershipRepository.load(widget.identity.accountId);
    if (mounted) {
      setState(() {
        plan = value;
        state = loaded;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_businessText(context, 'Membership', 'सदस्यता')),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoBusinessNotice(),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            title: Text(
              _businessText(context, 'Current plan', 'वर्तमान योजना'),
            ),
            subtitle: Text(
              '${plan == 'free' ? 'Free membership' : 'Priority demo membership'} · ${state?.active == true ? 'active' : 'expired/suspended'}\nExpires ${state?.expiresAt.toLocal().toString().split(' ').first ?? 'demo'}',
            ),
            trailing: Chip(label: Text(plan == 'free' ? 'Free' : 'Paid demo')),
          ),
        ),
        const SizedBox(height: 12),
        const _PlanCard(
          title: 'Free membership',
          details: 'Eligible free fallback opportunities only.',
          value: 'free',
        ),
        const _PlanCard(
          title: 'Priority demo membership',
          details: 'Eligible paid-first opportunity fixture. No real commercial price or payment.',
          value: 'paid-demo',
        ),
      ],
    ),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.details,
    required this.value,
  });
  final String title, details, value;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(title),
      subtitle: Text(details),
      trailing: TextButton(
        onPressed: () =>
            (context
                    .findAncestorStateOfType<
                      _TechnicianSubscriptionScreenState
                    >())
                ?._choose(value),
        child: const Text('Select demo'),
      ),
    ),
  );
}

class TechnicianReputationScreen extends StatelessWidget {
  const TechnicianReputationScreen({super.key, required this.identity});
  final TechnicianIdentity identity;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        _businessText(context, 'Verified reviews', 'सत्यापित समीक्षाएँ'),
      ),
    ),
    body: FutureBuilder<List<PublishedServiceReview>>(
      future: MarketplaceStore.publishedFor(identity.providerId),
      builder: (context, snapshot) {
        final reviews = snapshot.data ?? const <PublishedServiceReview>[];
        final summary = ReviewSummary(reviews.map((review) => review.stars));
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _DemoBusinessNotice(),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                title: Text('★ ${summary.average?.toStringAsFixed(1) ?? '—'}'),
                subtitle: Text('${summary.total} verified job reviews'),
              ),
            ),
            for (final review in reviews)
              Card(
                child: ListTile(
                  title: Text('★ ${review.stars}'),
                  subtitle: Text(
                    review.text.isEmpty
                        ? 'Verified completed job'
                        : review.text,
                  ),
                ),
              ),
            if (reviews.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No published verified reviews yet.'),
              ),
          ],
        );
      },
    ),
  );
}

class TechnicianBankSummaryScreen extends StatelessWidget {
  const TechnicianBankSummaryScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bank account')),
    body: ListView(
      padding: EdgeInsets.all(16),
      children: [
        const _DemoBusinessNotice(),
        const Card(
          child: ListTile(
            title: Text('•••• •••• 4821'),
            subtitle: Text('Masked demo account · verification required'),
          ),
        ),
        Text('No bank details are collected or settled in this local demo.'),
      ],
    ),
  );
}

class _MoneyTile extends StatelessWidget {
  const _MoneyTile(this.label, this.paise);
  final String label;
  final int paise;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Text(label, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            _money(paise),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

String _money(int paise) => '₹${(paise / 100).toStringAsFixed(0)}';

class _DemoBusinessNotice extends StatelessWidget {
  const _DemoBusinessNotice();
  @override
  Widget build(BuildContext context) => Text(
    _businessText(
      context,
      'Local demo data; no real payment, payout or subscription is performed.',
      'स्थानीय डेमो डेटा; कोई वास्तविक भुगतान, निकासी या सदस्यता नहीं होती।',
    ),
    style: Theme.of(context).textTheme.bodySmall,
  );
}
