import '../../auth/domain/service_catalog.dart';
import 'customer_discovery_models.dart';
import 'service_coverage.dart';
import 'discovery_search.dart';

enum DiscoverySort { local, rating, experience }

/// Local catalog IDs and the trade names in the existing marketplace seed are
/// different vocabularies. Keep that join explicit; never join on translated UI.
const _trades = <String, Set<String>>{
  'plumbing': {'Plumbing'},
  'electrical': {'Electrical', 'Emergency Electrical'},
  'ac-cooling': {'AC Repair', 'Commercial HVAC'},
  'carpentry': {'Carpentry'},
  'appliance-repair': {'Refrigerator', 'Washing Machine', 'Kitchen Repair'},
  'painting': {'Painting', 'Waterproofing'},
  'civil-construction': {'Facility Management', 'Industrial Maintenance'},
  'it-networking': {'Networking', 'CCTV Installation'},
};
const _specialties = <String, Set<String>>{
  'appliance-refrigerator': {'Refrigerator'},
  'appliance-washing-machine': {'Washing Machine'},
  'appliance-microwave': {'Microwave'},
  'appliance-tv': {'Television'},
  'it-wifi': {'Networking'},
  'it-cctv': {'CCTV Installation'},
  'civil-masonry': {'Masonry'},
  'civil-tiles': {'Flooring'},
};
bool catalogText(String query, String en, String? hi) =>
    searchText(query).isEmpty || searchScore(query, [en, hi ?? '']) > 0;
bool matchesTrade(
  CustomerProfessional p,
  ServiceCategory category, [
  ServiceSubcategory? service,
]) => p.services.any(
  (_specialties[service?.id] ?? _trades[category.id] ?? <String>{}).contains,
);

Set<String> catalogTrades(String category, String? service) =>
    _specialties[service] ?? _trades[category] ?? {};
bool localProvider(CustomerProfessional p, String? address) =>
    p.active && ServiceArea.resolve(address)?.distance(p) != null;
List<CustomerProfessional> discoveryResults({
  required List<CustomerProfessional> people,
  required List<ServiceCategory> catalog,
  String query = '',
  ServiceCategory? category,
  ServiceSubcategory? service,
  String? location,
  ProfessionalAccountType? type,
  bool localOnly = false,
  bool experienced = false,
  bool topRated = false,
  DiscoverySort sort = DiscoverySort.local,
}) {
  final q = searchText(query);
  final matchingTrades = <String, int>{};
  if (q.isNotEmpty) {
    for (final c in catalog) {
      final score = categorySearchScore(q, c);
      for (final trade in _trades[c.id] ?? <String>{}) {
        if (score > 0) matchingTrades[trade] = score ~/ 2;
      }
      for (final s in c.subcategories) {
        final score = serviceSearchScore(q, c, s);
        if (score > 0) {
          for (final trade
              in _specialties[s.id] ?? _trades[c.id] ?? <String>{}) {
            if (score > (matchingTrades[trade] ?? 0)) {
              matchingTrades[trade] = score;
            }
          }
        }
      }
    }
  }
  int relevance(CustomerProfessional p) {
    var score = searchScore(q, [
      p.name,
      ...p.services,
      p.location ?? '',
      if (p.services.contains('AC Repair'))
        'ac service ac installation cooling air conditioner एसी सर्विस सफाई',
      '${p.name} ${p.services.join(' ')} ${p.location ?? ''}',
    ]);
    for (final trade in p.services) {
      // A category expansion must not outrank the professional's literal skill.
      final mapped = (matchingTrades[trade] ?? 0).clamp(0, 400);
      if (mapped > score) score = mapped;
    }
    return score;
  }

  final result = people
      .where(
        (p) =>
            (category == null || matchesTrade(p, category, service)) &&
            (type == null || p.accountType == type) &&
            (!localOnly || localProvider(p, location)) &&
            (!experienced || (p.experienceYears ?? 0) >= 5) &&
            (!topRated || (p.rating ?? 0) >= 4.5) &&
            (q.isEmpty || relevance(p) > 0),
      )
      .toList();
  num rank(CustomerProfessional p) => switch (sort) {
    DiscoverySort.local => switch (ServiceArea.resolve(location)?.distance(p)) {
      final double km => const OrganicPolicy().score(p, km),
      null => 0,
    },
    DiscoverySort.rating => p.rating ?? 0,
    DiscoverySort.experience => p.experienceYears ?? 0,
  };
  result.sort((a, b) {
    if (q.isNotEmpty && sort == DiscoverySort.local) {
      final order = relevance(b).compareTo(relevance(a));
      if (order != 0) return order;
    }
    final order = rank(b).compareTo(rank(a));
    return order != 0 ? order : a.name.compareTo(b.name);
  });
  return result;
}

String discoverySpecialization(
  CustomerProfessional person,
  List<ServiceCategory> catalog, {
  String query = '',
  ServiceCategory? category,
  ServiceSubcategory? service,
}) {
  var best = -1;
  var result = person.services.firstOrNull ?? '';
  for (final skill in person.services) {
    var score = searchScore(query, [skill]);
    if (category != null &&
        (_specialties[service?.id] ?? _trades[category.id] ?? <String>{})
            .contains(skill)) {
      score += 2000;
    }
    for (final c in catalog) {
      if ((_trades[c.id] ?? <String>{}).contains(skill)) {
        final mapped = categorySearchScore(query, c) ~/ 4;
        if (mapped > score) score = mapped;
      }
    }
    if (score > best) {
      best = score;
      result = skill;
    }
  }
  return result;
}
