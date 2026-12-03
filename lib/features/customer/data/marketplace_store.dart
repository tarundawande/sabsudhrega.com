import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/data/demo_session_store.dart';
import '../../auth/domain/account_type.dart';
import '../../auth/domain/service_catalog_repository.dart';
import '../domain/discovery_index.dart';
import '../domain/service_coverage.dart';
import '../domain/service_review.dart';
import '../domain/customer_discovery_models.dart';
import 'customer_discovery_repository.dart';
import 'public_professional_repository.dart';

enum ProviderChoice { individual, company, both }

enum Channel { phone, message, email }

enum LeadAction { accept, decline, timeout }

enum MarketState {
  draft,
  submitted,
  finding,
  awaiting,
  matched,
  quotation,
  confirmed,
  scheduled,
  working,
  completed,
  cancelled,
  unmatched,
}

class DispatchPolicy {
  const DispatchPolicy({
    this.window = const Duration(minutes: 15),
    this.radius = 10,
    this.expansion = 10,
    this.retries = 2,
    this.freeFallback = true,
  });
  final Duration window;
  final double radius, expansion;
  final int retries;
  final bool freeFallback;
}

class Candidate {
  const Candidate(
    this.id,
    this.name,
    this.type,
    this.trades,
    this.area,
    this.km,
    this.plan, {
    this.available = true,
    this.capacity = 1,
    this.qualified = true,
    this.verified = true,
    this.active = true,
    this.restricted = false,
    this.leadEligible = true,
    this.branchDistances = const {},
    this.radiusKm = double.infinity,
    this.specialties = const {'Inspection', 'Repair', 'Maintenance'},
  });
  final String id, name, area, plan;
  final ProviderChoice type;
  final List<String> trades;
  final Set<String> specialties;
  final double km;
  final Map<String, double> branchDistances;
  final double radiusKm;
  double distanceFor(RequirementInput d) =>
      (branchDistances[d.area] ?? km) +
      (ServiceArea.resolve(d.address)?.city == d.area
          ? ServiceArea.resolve(d.address)!.offset
          : 0);
  final bool available, qualified, verified, active, restricted, leadEligible;
  final int capacity;
}

/// Distances are fixed offsets from a demo area centre, never GPS readings.
Future<List<Candidate>> demoCandidates() async => [
  for (final p
      in await const DemoCustomerDiscoveryRepository()
          .loadRecommendedProfessionals())
    Candidate(
      p.id,
      p.name,
      p.accountType == ProfessionalAccountType.individualTechnician
          ? ProviderChoice.individual
          : ProviderChoice.company,
      p.services,
      p.location!,
      p.distanceKm!,
      int.parse(p.id.split('-').last).isEven ? 'paid' : 'free',
      branchDistances: p.branchDistances,
      radiusKm: p.radiusKm,
    ),
  for (final p in localLeadProfessionals)
    Candidate(
      p.id,
      p.name,
      ProviderChoice.individual,
      p.services,
      p.location!,
      p.distanceKm!,
      p.id == 'local-electric-a' ? 'paid' : 'free',
    ),
];

List<Candidate> ranked(
  List<Candidate> pool,
  RequirementInput d,
  double radius,
  DispatchPolicy policy,
) =>
    pool
        .where(
          (p) =>
              (d.directId == null || p.id == d.directId) &&
              (d.type == ProviderChoice.both || p.type == d.type) &&
              p.type != ProviderChoice.both &&
              p.active &&
              p.leadEligible &&
              !p.restricted &&
              p.qualified &&
              p.verified &&
              p.available &&
              p.capacity > 0 &&
              (p.plan == 'paid' ||
                  p.plan == 'free' &&
                      (policy.freeFallback || d.directId != null)) &&
              (p.area == d.area || p.branchDistances.containsKey(d.area)) &&
              p.distanceFor(d) <= radius &&
              (p.type == ProviderChoice.company ||
                  p.distanceFor(d) <= p.radiusKm) &&
              p.trades.contains(d.category) &&
              p.specialties.contains(d.subcategory),
        )
        .toList()
      ..sort((a, b) {
        final group = (a.plan == 'paid' ? 0 : 1).compareTo(
          b.plan == 'paid' ? 0 : 1,
        );
        if (group != 0) return group;
        final dist = a.distanceFor(d).compareTo(b.distanceFor(d));
        return dist != 0 ? dist : a.id.compareTo(b.id);
      });

class RequirementInput {
  const RequirementInput({
    required this.title,
    required this.description,
    required this.category,
    required this.subcategory,
    required this.area,
    required this.address,
    required this.when,
    required this.type,
    required this.channels,
    required this.consent,
    this.directId,
    this.serviceId,
    this.kind = 'service',
    this.urgent = false,
    this.commercial = false,
    this.budget,
    this.media = const [],
  });
  final String title, description, category, subcategory, area, address, kind;
  final String? directId, serviceId;
  final DateTime when;
  final ProviderChoice type;
  final Set<Channel> channels;
  final bool consent, urgent, commercial;
  final double? budget;
  final List<String> media;
  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'category': category,
    'subcategory': subcategory,
    'area': area,
    'address': address,
    'when': when.toIso8601String(),
    'type': type.name,
    'channels': channels.map((e) => e.name).toList(),
    'consent': consent,
    'directId': directId,
    'serviceId': serviceId,
    'kind': kind,
    'urgent': urgent,
    'commercial': commercial,
    'budget': budget,
    'media': media,
  };
  factory RequirementInput.fromJson(Map d) => RequirementInput(
    title: d['title'],
    description: d['description'],
    category: d['category'],
    subcategory: d['subcategory'],
    area: d['area'],
    address: d['address'],
    when: DateTime.parse(d['when']),
    type: ProviderChoice.values.byName(d['type']),
    channels: {for (final v in d['channels']) Channel.values.byName(v)},
    consent: d['consent'],
    directId: d['directId'],
    serviceId: d['serviceId'],
    kind: d['kind'],
    urgent: d['urgent'],
    commercial: d['commercial'],
    budget: (d['budget'] as num?)?.toDouble(),
    media: List<String>.from(d['media']),
  );
}

class Requirement {
  Requirement(this.id, this.input, this.queue, this.radius);
  final String id;
  final RequirementInput input;
  List<String> queue;
  double radius;
  int index = 0, retries = 0;
  String? matchedId;
  DateTime? deadline;
  MarketState state = MarketState.submitted;
  final List<Map<String, dynamic>> history = [];
  int readCount = 0;
  String? get offered => state == MarketState.awaiting ? queue[index] : null;
  String? get grant =>
      state == MarketState.cancelled || state == MarketState.unmatched
      ? null
      : input.directId ?? matchedId;
  Set<Channel> providerChannels(String provider) =>
      grant == provider ? input.channels : {};
  Set<Channel> customerChannels(String provider) =>
      matchedId == provider && grant == provider ? input.channels : {};

  // Never show an unreviewed note containing obvious contact or address data
  // in the local offer preview. Production requires moderated media/text.
  String? get previewDescription {
    final text = input.description;
    if (text.toLowerCase().contains(input.address.toLowerCase()) ||
        RegExp(
          r'@|https?:|www\.|\w+\.\w{2,}|(?:\+?\d[\s().-]*){7,}',
          caseSensitive: false,
        ).hasMatch(text)) {
      return null;
    }
    return text;
  }

  void event(String code, DateTime at, [String? provider]) => history.add({
    'code': code,
    'at': at.toIso8601String(),
    'provider': ?provider,
  });
  void move(MarketState next, DateTime now) {
    state = next;
    event(next.name, now);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'input': input.toJson(),
    'queue': queue,
    'radius': radius,
    'index': index,
    'retries': retries,
    'matched': matchedId,
    'deadline': deadline?.toIso8601String(),
    'state': state.name,
    'history': history,
    'readCount': readCount,
  };
  factory Requirement.fromJson(Map d) =>
      Requirement(
          d['id'],
          RequirementInput.fromJson(d['input']),
          List<String>.from(d['queue']),
          (d['radius'] as num).toDouble(),
        )
        ..index = d['index']
        ..retries = d['retries']
        ..matchedId = d['matched']
        ..readCount = d['readCount'] ?? 0
        ..deadline = DateTime.tryParse(d['deadline'] ?? '')
        ..state = MarketState.values.byName(d['state'])
        ..history.addAll(List<Map<String, dynamic>>.from(d['history']));
}

abstract interface class BookingRepository {
  Future<List<Requirement>> list();
  Future<Requirement> perform(
    Requirement snapshot,
    JobAction action, {
    String text,
    DateTime? slot,
    int stars,
  });
}

class MarketplaceStore implements BookingRepository {
  MarketplaceStore({
    required this.owner,
    required this.pool,
    this.policy = const DispatchPolicy(),
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;
  final String owner;
  final List<Candidate> pool;
  final DispatchPolicy policy;
  final DateTime Function() clock;
  static final changes = ValueNotifier(0);
  static final reviewChanges = ValueNotifier(0);
  static Future<void>? _tail;
  static Future<MarketplaceStore?> current() async {
    final a = await DemoSessionStore.load();
    if (a == null ||
        ![
          AccountType.individualCustomer,
          AccountType.corporateCustomerCompany,
        ].contains(a.accountType)) {
      return null;
    }
    return MarketplaceStore(owner: a.id, pool: await demoCandidates());
  }

  String get _key => 'marketplace_demo_v1:$owner';
  Candidate? candidate(String? id) => pool.where((c) => c.id == id).firstOrNull;
  Future<T> _serial<T>(Future<T> Function() fn) {
    final f = (_tail ?? Future<void>.value()).then((_) => fn());
    final tail = f.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    _tail = tail;
    tail.whenComplete(() {
      if (identical(_tail, tail)) _tail = null;
    });
    return f;
  }

  Future<List<Requirement>> _read() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    return _decodeRequirements(raw);
  }

  static List<Requirement> _decodeRequirements(String? raw) {
    if (raw == null) return [];
    try {
      final value = jsonDecode(raw);
      if (value is! List) return [];
      final rows = <Requirement>[];
      for (final item in value) {
        if (item is! Map) continue;
        try {
          rows.add(Requirement.fromJson(item));
        } on Object {
          // Preserve readable records when one local record is corrupt.
        }
      }
      return rows;
    } on Object {
      return [];
    }
  }

  Future<void> _save(List<Requirement> rows) async {
    if (!await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode(rows.map((e) => e.toJson()).toList()),
    )) {
      throw StateError('Storage unavailable');
    }
    changes.value++;
  }

  void _offer(Requirement r, DateTime at) {
    if (r.index >= r.queue.length) {
      r.deadline = null;
      r.move(MarketState.unmatched, at);
      return;
    }
    r.deadline = at.add(policy.window);
    r.move(MarketState.awaiting, at);
    r.event('offered', at, r.offered);
  }

  bool _expire(Requirement r, DateTime at) {
    if (r.deadline == null || at.isBefore(r.deadline!)) return false;
    r.event('timeout', at, r.offered);
    r.index++;
    _offer(r, at);
    return true;
  }

  @override
  Future<List<Requirement>> list() => _serial(() async {
    final rows = await _read();
    bool changed = false;
    for (final r in rows) {
      if (_expire(r, clock())) changed = true;
    }
    if (changed) await _save(rows);
    return rows;
  });
  Future<Requirement> markRead(Requirement snapshot) => _update(
    snapshot.id,
    (r, _) => r.readCount = snapshot.history.length.clamp(
      r.readCount,
      r.history.length,
    ),
  );
  Future<Requirement> submit(RequirementInput d) => _serial(() async {
    final now = clock();
    if (d.title.trim().length < 3 ||
        d.description.trim().length < 10 ||
        d.address.trim().length < 3 ||
        d.category.isEmpty ||
        d.subcategory.isEmpty ||
        d.area.isEmpty ||
        d.channels.isEmpty ||
        !d.consent ||
        !d.when.isAfter(now) ||
        (d.budget != null && (!d.budget!.isFinite || d.budget! < 0))) {
      throw ArgumentError('Invalid requirement');
    }
    final q = ranked(pool, d, policy.radius, policy);
    if (d.directId != null) {
      if (q.length != 1) {
        throw StateError(
          'Selected professional unavailable for this area or service',
        );
      }
      if (d.serviceId != null) {
        final p = await const DemoPublicProfessionalRepository().find(
          d.directId!,
        );
        final categories = await const LocalDemoServiceCatalogRepository()
            .loadCategories();
        final catalogMatch =
            p != null &&
            categories.any(
              (category) => category.subcategories.any(
                (service) =>
                    service.id == d.serviceId &&
                    matchesTrade(p.identity, category, service),
              ),
            );
        if (p?.service(d.serviceId!) == null && !catalogMatch) {
          throw ArgumentError('Service owner mismatch');
        }
      }
    }
    final rows = await _read();
    final r = Requirement(
      'MR-${now.microsecondsSinceEpoch}-${rows.length}',
      d,
      [for (final c in q) c.id],
      policy.radius,
    );
    r.event('submitted', now);
    if (d.directId == null) {
      r.move(MarketState.finding, now);
    } else {
      r.event('unlock', now, d.directId);
    }
    _offer(r, now);
    await _save([r, ...rows]);
    return r;
  });
  Future<Requirement> _update(
    String id,
    void Function(Requirement, DateTime) edit,
  ) => _serial(() async {
    final rows = await _read();
    final r = rows.firstWhere((e) => e.id == id);
    final now = clock();
    if (_expire(r, now)) await _save(rows);
    edit(r, now);
    await _save(rows);
    return r;
  });
  Future<Requirement> respond(
    String id,
    String provider,
    DateTime deadline,
    LeadAction action,
  ) => _update(id, (r, now) {
    if (r.offered != provider || deadline != r.deadline) {
      throw StateError('Offer no longer active');
    }
    r.event(action.name, now, provider);
    if (action == LeadAction.accept) {
      r.matchedId = provider;
      r.deadline = null;
      r.move(MarketState.matched, now);
      if (r.input.directId == null) r.event('unlock', now, provider);
      r.move(MarketState.quotation, now);
    } else {
      r.index++;
      _offer(r, now);
    }
  });

  /// Local provider-side seam for the demo technician inbox. Production must
  /// authorize the provider and requirement on the server before any command.
  static Future<Requirement> providerPerform({
    required String buyerId,
    required String providerId,
    required String requirementId,
    required JobAction action,
    String text = '',
    DateTime? slot,
    int? visitPaise,
    int? labourPaise,
    int? partsPaise,
    int? expiryDays,
  }) async {
    final store = MarketplaceStore(
      owner: buyerId,
      pool: await demoCandidates(),
    );
    final row = (await store.list()).firstWhere(
      (requirement) => requirement.id == requirementId,
    );
    if (row.matchedId != providerId || row.state == MarketState.cancelled) {
      throw StateError('Provider is not authorized for this requirement');
    }
    return store.perform(
      row,
      action,
      text: text,
      slot: slot,
      visitPaise: visitPaise,
      labourPaise: labourPaise,
      partsPaise: partsPaise,
      expiryDays: expiryDays,
    );
  }

  /// Returns requirements from local buyer partitions for the provider demo
  /// inbox. The server equivalent is an authenticated provider offer query.
  static Future<List<(String buyerId, Requirement requirement)>>
  providerRequirements(String providerId) async {
    final preferences = await SharedPreferences.getInstance();
    final rows = <(String, Requirement)>[];
    for (final key in preferences.getKeys()) {
      if (!key.startsWith('marketplace_demo_v1:')) continue;
      final buyerId = key.substring('marketplace_demo_v1:'.length);
      try {
        final requirements = await MarketplaceStore(
          owner: buyerId,
          pool: await demoCandidates(),
        ).list();
        for (final requirement in requirements) {
          if (requirement.queue.contains(providerId) ||
              requirement.matchedId == providerId) {
            rows.add((buyerId, requirement));
          }
        }
      } on Object {
        // Invalid buyer partitions are ignored until their owner refreshes.
      }
    }
    return rows;
  }

  Future<Requirement> cancel(String id) => _update(id, (r, now) {
    if ([
      MarketState.cancelled,
      MarketState.completed,
      MarketState.working,
    ].contains(r.state)) {
      throw StateError('Closed');
    }
    r.deadline = null;
    r.move(MarketState.cancelled, now);
  });
  Future<Requirement> retry(String id, {bool expand = false}) => _update(id, (
    r,
    now,
  ) {
    if (r.state != MarketState.unmatched || r.retries >= policy.retries) {
      throw StateError('Retry unavailable');
    }
    r.retries++;
    if (expand) r.radius += policy.expansion;
    r.queue = ranked(pool, r.input, r.radius, policy).map((c) => c.id).toList();
    r.index = 0;
    r.move(MarketState.finding, now);
    _offer(r, now);
    if (r.input.directId != null && r.offered != null) {
      r.event('unlock', now, r.offered);
    }
  });

  @override
  Future<Requirement> perform(
    Requirement snapshot,
    JobAction action, {
    String text = '',
    DateTime? slot,
    int stars = 0,
    int? visitPaise,
    int? labourPaise,
    int? partsPaise,
    int? expiryDays,
  }) {
    if (action == JobAction.review) {
      return submitReview(snapshot.id, ReviewDraft(stars, text: text));
    }
    return _update(snapshot.id, (r, now) {
      if (snapshot.history.length != r.history.length ||
          !r.actions(now).contains(action)) {
        throw StateError('Refresh this requirement');
      }
      final payload = <String, dynamic>{};
      switch (action) {
        case JobAction.issueQuote:
          final visit = visitPaise ?? 15000;
          final labour = labourPaise ?? (r.input.commercial ? 120000 : 60000);
          final parts = partsPaise ?? 0;
          if ([visit, labour, parts].any((value) => value < 0)) {
            throw ArgumentError('Quote amounts cannot be negative');
          }
          payload.addAll({
            'revision': r.events(JobAction.issueQuote).length + 1,
            'expires': now
                .add(Duration(days: expiryDays ?? 3))
                .toIso8601String(),
            'visitPaise': visit,
            'labourPaise': labour,
            'partsPaise': parts,
          });
        case JobAction.proposeSlot:
          if (slot == null || !slot.isAfter(now)) {
            throw ArgumentError('Future slot required');
          }
          payload['slot'] = slot.toIso8601String();
        case JobAction.message:
        case JobAction.demoReply:
        case JobAction.complaint:
        case JobAction.workReport:
        case JobAction.resolveComplaint:
        case JobAction.resolveWarranty:
          if (text.trim().length <
                  ([JobAction.message, JobAction.demoReply].contains(action)
                      ? 1
                      : 8) ||
              text.trim().length > 2000) {
            throw ArgumentError('Invalid note');
          }
          payload['text'] = text.trim();
        case JobAction.activateAmc:
          payload.addAll({
            'visits': 2,
            'until': now.add(const Duration(days: 365)).toIso8601String(),
          });
        default:
          break;
      }
      r.history.add({
        'code': action.name,
        'at': now.toIso8601String(),
        'provider': r.matchedId,
        ...payload,
      });
      switch (action) {
        case JobAction.confirmBooking:
          r.move(MarketState.confirmed, now);
        case JobAction.agreeSlot:
          r.move(MarketState.scheduled, now);
        case JobAction.startWork:
          r.move(MarketState.working, now);
        case JobAction.completeWork:
          r.move(MarketState.completed, now);
        default:
          break;
      }
    });
  }

  Future<Requirement> submitReview(String job, ReviewDraft draft) =>
      _serial(() async {
        final actor = await DemoSessionStore.load();
        if (actor?.id != owner ||
            ![
              AccountType.individualCustomer,
              AccountType.corporateCustomerCompany,
            ].contains(actor?.accountType)) {
          throw StateError('Customer session required');
        }
        draft.validate();
        final rows = await _read();
        final r = rows.firstWhere((e) => e.id == job);
        if (!r.pendingReview) throw StateError('Review unavailable');
        r.history.add({
          'code': JobAction.review.name,
          'schema': 2,
          'owner': owner,
          'job': r.id,
          'provider': r.matchedId,
          'service': r.input.serviceId ?? r.input.subcategory,
          'category': r.input.category,
          'at': clock().toUtc().toIso8601String(),
          'stars': draft.stars,
          'text': draft.text,
          'tags': draft.tags.map((e) => e.name).toList(),
          'photos': draft.photos,
        });
        await _save(rows);
        reviewChanges.value++;
        return r;
      });

  static Future<List<PublishedServiceReview>> publishedFor(
    String provider,
  ) async => (await publishedReviews({provider}))[provider] ?? [];
  static Future<Map<String, List<PublishedServiceReview>>> publishedReviews(
    Set<String> providers,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final result = <String, List<PublishedServiceReview>>{};
    const prefix = 'marketplace_demo_v1:';
    for (final k in prefs.getKeys().where((k) => k.startsWith(prefix))) {
      for (final r in _decodeRequirements(prefs.getString(k))) {
        final e = r.latest(JobAction.review);
        if (!r.confirmedService ||
            !providers.contains(r.matchedId) ||
            e == null ||
            e['schema'] != 2 ||
            e['job'] != r.id ||
            e['provider'] != r.matchedId ||
            e['owner'] != k.substring(prefix.length)) {
          continue;
        }
        (result[r.matchedId!] ??= []).add(
          PublishedServiceReview(
            stars: e['stars'],
            date: DateTime.parse(e['at']),
            category: r.input.category,
            text: safeReviewNotes.contains(e['text']) ? e['text'] : '',
            tags: [
              for (final t in QualityTag.values)
                if ((e['tags'] as List).contains(t.name)) t,
            ],
            photos: [
              for (final p in e['photos'])
                if (p == sampleWorkPhoto) sampleWorkPhoto,
            ],
          ),
        );
      }
    }
    for (final reviews in result.values) {
      reviews.sort((a, b) => b.date.compareTo(a.date));
    }
    return result;
  }

  static Future<List<CustomerProfessional>> discoveryRatings(
    List<CustomerProfessional> people,
  ) async {
    final reviews = await publishedReviews(people.map((p) => p.id).toSet());
    return [
      for (final p in people)
        p.withRating(
          reviews[p.id] == null
              ? null
              : reviews[p.id]!.fold<int>(0, (sum, r) => sum + r.stars) /
                    reviews[p.id]!.length,
          reviews[p.id]?.length ?? 0,
        ),
    ];
  }
}

enum JobAction {
  issueQuote,
  acceptQuote,
  rejectQuote,
  confirmBooking,
  proposeSlot,
  agreeSlot,
  startWork,
  workReport,
  completeWork,
  startPayment,
  failPayment,
  settlePayment,
  review,
  warranty,
  amc,
  message,
  demoReply,
  resolveComplaint,
  resolveWarranty,
  activateAmc,
  complaint,
}

extension BookingSummary on Requirement {
  bool get confirmedService =>
      state == MarketState.completed &&
      matchedId != null &&
      latest(JobAction.workReport)?['provider'] == matchedId &&
      latest(JobAction.completeWork)?['provider'] == matchedId;
  bool get pendingReview =>
      confirmedService && latest(JobAction.review) == null;
  Iterable<Map<String, dynamic>> events(JobAction action) =>
      history.where((e) => e['code'] == action.name);
  Map<String, dynamic>? latest(JobAction action) => events(action).lastOrNull;
  JobAction? lastOf(Set<JobAction> actions) {
    for (final e in history.reversed) {
      for (final a in actions) {
        if (e['code'] == a.name) return a;
      }
    }
    return null;
  }

  int get totalPaise {
    final q = latest(JobAction.issueQuote);
    return q == null
        ? 0
        : (q['visitPaise'] + q['labourPaise'] + q['partsPaise']) as int;
  }

  bool get canMessage =>
      matchedId != null &&
      customerChannels(matchedId!).contains(Channel.message);
  DateTime? get proposedTime =>
      DateTime.tryParse(latest(JobAction.proposeSlot)?['slot'] ?? '');
  String? get invoiceId => state == MarketState.completed ? 'INV-$id' : null;
  String? get receiptId =>
      latest(JobAction.settlePayment) != null ? 'RCT-$id' : null;
  Set<JobAction> actions(DateTime now) {
    final allowed = <JobAction>{
      if (canMessage) JobAction.message,
      if (canMessage && latest(JobAction.message) != null) JobAction.demoReply,
      if (latest(JobAction.complaint) == null) JobAction.complaint,
      if (latest(JobAction.complaint) != null &&
          latest(JobAction.resolveComplaint) == null)
        JobAction.resolveComplaint,
    };
    if (matchedId == null || state == MarketState.cancelled) return allowed;
    switch (state) {
      case MarketState.quotation:
        final q = latest(JobAction.issueQuote);
        final fresh = q != null && DateTime.parse(q['expires']).isAfter(now);
        final last = lastOf({
          JobAction.issueQuote,
          JobAction.acceptQuote,
          JobAction.rejectQuote,
        });
        if (!fresh || last == JobAction.rejectQuote) {
          allowed.add(JobAction.issueQuote);
        } else if (last == JobAction.issueQuote) {
          allowed.addAll([JobAction.acceptQuote, JobAction.rejectQuote]);
        } else {
          allowed.add(JobAction.confirmBooking);
        }
      case MarketState.confirmed:
      case MarketState.scheduled:
        allowed.add(JobAction.proposeSlot);
        final pending =
            lastOf({JobAction.proposeSlot, JobAction.agreeSlot}) ==
            JobAction.proposeSlot;
        if (pending && proposedTime!.isAfter(now)) {
          allowed.add(JobAction.agreeSlot);
        }
        if (state == MarketState.scheduled && !pending) {
          allowed.add(JobAction.startWork);
        }
      case MarketState.working:
        allowed.add(
          latest(JobAction.workReport) == null
              ? JobAction.workReport
              : JobAction.completeWork,
        );
      case MarketState.completed:
        if (latest(JobAction.warranty) != null &&
            latest(JobAction.resolveWarranty) == null) {
          allowed.add(JobAction.resolveWarranty);
        }
        if (latest(JobAction.amc) != null &&
            latest(JobAction.activateAmc) == null) {
          allowed.add(JobAction.activateAmc);
        }
        if (receiptId == null) {
          if (lastOf({JobAction.startPayment, JobAction.failPayment}) ==
              JobAction.startPayment) {
            allowed.addAll([JobAction.failPayment, JobAction.settlePayment]);
          } else {
            allowed.add(JobAction.startPayment);
          }
        }
        if (pendingReview) allowed.add(JobAction.review);
        if (input.subcategory == 'Repair' &&
            latest(JobAction.warranty) == null &&
            DateTime.parse(latest(JobAction.completeWork)!['at'])
                .add(const Duration(days: 30))
                .isAfter(now)) {
          allowed.add(JobAction.warranty);
        }
        if ([
              'AC Repair',
              'Electrical',
              'Plumbing',
              'Commercial HVAC',
            ].contains(input.category) &&
            latest(JobAction.amc) == null) {
          allowed.add(JobAction.amc);
        }
      default:
        break;
    }
    return allowed;
  }
}
