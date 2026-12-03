import 'dart:math' as math;

import 'customer_discovery_models.dart';

const cityCentres = <String, (double, double)>{
  'Mumbai': (19.076, 72.878),
  'Pune': (18.520, 73.857),
  'Bengaluru': (12.972, 77.595),
  'Hyderabad': (17.385, 78.487),
  'Chennai': (13.083, 80.271),
  'Delhi': (28.614, 77.209),
  'Noida': (28.535, 77.391),
  'Ahmedabad': (23.023, 72.571),
  'Jaipur': (26.912, 75.787),
  'Kochi': (9.931, 76.267),
};
const _zones = <String, (String, double)>{
  'baner': ('Pune', 1.0),
  '411045': ('Pune', 1.0),
  'kothrud': ('Pune', 0.5),
  '411038': ('Pune', 0.5),
  'wagholi': ('Pune', 8.0),
  '412207': ('Pune', 8.0),
  '411001': ('Pune', 0.0),
  '400001': ('Mumbai', 0.0),
  'bandra': ('Mumbai', 2.0),
  '400050': ('Mumbai', 2.0),
  '560001': ('Bengaluru', 0.0),
  '500001': ('Hyderabad', 0.0),
  '600001': ('Chennai', 0.0),
  '110001': ('Delhi', 0.0),
  '201301': ('Noida', 0.0),
  '380001': ('Ahmedabad', 0.0),
  '302001': ('Jaipur', 0.0),
  '682001': ('Kochi', 0.0),
  'पुणे': ('Pune', 0.0),
  'मुंबई': ('Mumbai', 0.0),
  'बाणेर': ('Pune', 1.0),
  'कोथरूड': ('Pune', 0.5),
};

class ServiceArea {
  const ServiceArea(this.city, this.offset);
  final String city;
  final double offset;
  static ServiceArea? resolve(String? label) {
    final tokens = (label ?? '')
        .toLowerCase()
        .split(RegExp(r'[\s,;:/()-]+'))
        .toSet();
    final cities = {
      for (final c in cityCentres.keys)
        if (tokens.contains(c.toLowerCase())) c,
    };
    double offset = 0;
    for (final entry in _zones.entries) {
      if (tokens.contains(entry.key)) {
        cities.add(entry.value.$1);
        offset = math.max(offset, entry.value.$2);
      }
    }
    return cities.length == 1 ? ServiceArea(cities.single, offset) : null;
  }

  static String? nearbyCity(double lat, double lon) {
    String? best;
    double threshold = 20;
    for (final e in cityCentres.entries) {
      final dy = (lat - e.value.$1) * 111;
      final dx = (lon - e.value.$2) * 111 * math.cos(lat * math.pi / 180);
      final km = math.sqrt(dx * dx + dy * dy);
      if (km < threshold) {
        threshold = km;
        best = e.key;
      }
    }
    return best;
  }

  double? distance(CustomerProfessional p) {
    if (p.accountType == ProfessionalAccountType.serviceProviderCompany) {
      final branch = p.branchDistances[city];
      if (branch != null) return branch + offset;
      if (p.location != city || p.distanceKm == null) return null;
      return p.distanceKm! + offset;
    }
    if (p.location != city || p.distanceKm == null) return null;
    final km = p.distanceKm! + offset;
    return km <= p.radiusKm ? km : null;
  }
}

class OrganicPolicy {
  const OrganicPolicy({
    this.priorStars = 3.5,
    this.priorCount = 5,
    this.ratingWeight = 1,
    this.distanceWeight = .12,
    this.workWeight = .10,
    this.skillWeight = .08,
    this.availabilityWeight = .6,
  });
  final double priorStars,
      priorCount,
      ratingWeight,
      distanceWeight,
      workWeight,
      skillWeight,
      availabilityWeight;
  double score(CustomerProfessional p, double km) {
    final count = p.reviewCount ?? 0;
    final reliable =
        ((p.rating ?? priorStars) * count + priorStars * priorCount) /
        (count + priorCount);
    return reliable * ratingWeight -
        km * distanceWeight +
        math.log(1 + (p.completedJobs ?? 0)) * workWeight +
        p.services.length * skillWeight +
        (p.available ? availabilityWeight : 0);
  }

  List<CustomerProfessional> ranked(
    Iterable<CustomerProfessional> all,
    String? label,
  ) {
    final area = ServiceArea.resolve(label);
    if (area == null) return [];
    final rows = all
        .where((p) => p.active && area.distance(p) != null)
        .toList();
    return rows..sort((a, b) {
      final d = score(
        b,
        area.distance(b)!,
      ).compareTo(score(a, area.distance(a)!));
      return d != 0 ? d : a.id.compareTo(b.id);
    });
  }
}
