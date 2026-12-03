import '../../auth/domain/service_catalog.dart';

/// Deterministic on-device matching. A short acronym must be a word/prefix,
/// never an arbitrary substring ("ac" must not match "machine").
String searchText(String value) {
  var result = value
      .toLowerCase()
      .replaceAll(RegExp(r'a\s*/\s*c'), 'ac')
      .replaceAll(RegExp(r'ए[.\s]*सी[.]?'), 'ac');
  result = result.replaceAll(RegExp(r'[^a-z0-9\u0900-\u097f]+'), ' ').trim();
  const equivalents = {
    'एसी': 'ac',
    'aircon': 'ac',
    'servicing': 'service',
    'सर्विस': 'service',
    'सफाई': 'cleaning',
    'safai': 'cleaning',
    'मरम्मत': 'repair',
    'lagana': 'installation',
    'लगाना': 'installation',
    'इंस्टॉलेशन': 'installation',
    'kharab': 'repair',
    'खराब': 'repair',
  };
  const ignored = {
    'and',
    'or',
    'for',
    'in',
    'the',
    'और',
    'का',
    'की',
    'के',
    'ka',
    'ki',
    'ke',
    'karna',
  };
  return result
      .split(RegExp(r'\s+'))
      .where((t) => !ignored.contains(t))
      .map((t) => equivalents[t] ?? t)
      .join(' ');
}

int searchScore(String query, Iterable<String> fields) {
  final q = searchText(query);
  if (q.isEmpty) return 0;
  final words = q.split(' ');
  var best = 0;
  for (final field in fields) {
    final text = searchText(field);
    if (text.isEmpty) continue;
    final tokens = text.split(' ');
    final score = text == q
        ? 1000
        : text.startsWith('$q ')
        ? 900
        : words.every(tokens.contains)
        ? 800
        : words.every(
            (w) =>
                tokens.any((t) => t == w || (w.length >= 2 && t.startsWith(w))),
          )
        ? 600
        : 0;
    if (score > best) best = score;
  }
  return best;
}

const _categoryAliases = <String, String>{
  'ac-cooling': 'ac repair air conditioner air conditioning cooling cooler thanda thandi hawa एसी एयर कंडीशनर कूलिंग ठंडा',
  'electrical':
      'electrician electric bijli wiring light इलेक्ट्रीशियन बिजली इलेक्ट्रिकल',
  'plumbing':
      'plumber plumbing nal paani pipe leak प्लंबर प्लम्बर नल पानी प्लंबिंग',
  'carpentry': 'carpenter furniture badhai lakdi बढ़ई फर्नीचर लकड़ी',
  'appliance-repair': 'appliance appliances home appliance उपकरण',
  'painting': 'painter painting rang putai paint पेंटर रंग पुताई पेंटिंग',
  'civil-construction': 'civil construction mistri masonry tiles flooring राजमिस्त्री निर्माण टाइल्स फ़्लोरिंग',
  'it-networking':
      'network networking wifi router cctv internet वाईफाई कैमरा नेटवर्किंग',
};
const _serviceAliases = <String, String>{
  'ac-service': 'ac repair ac servicing ac cleaning एसी सर्विस एसी सफाई',
  'ac-installation': 'ac installation ac fitting ac lagana एसी लगाना',
  'ac-gas': 'ac cooling gas refill ac thanda nahi एसी ठंडा नहीं',
  'ac-cooler': 'air cooler cooler repair कूलर मरम्मत',
  'appliance-refrigerator': 'fridge refrigerator frij फ्रिज',
  'appliance-washing-machine': 'washing machine washer वॉशिंग मशीन',
  'it-wifi': 'wifi router internet वाईफाई राउटर',
};
int categorySearchScore(String query, ServiceCategory c) => searchScore(query, [
  c.name,
  c.nameHi ?? '',
  '${c.name} ${c.nameHi ?? ''} ${_categoryAliases[c.id] ?? ''}',
]);
int serviceSearchScore(String query, ServiceCategory c, ServiceSubcategory s) {
  final direct = searchScore(query, [
    s.name,
    s.nameHi ?? '',
    '${s.name} ${s.nameHi ?? ''} ${_serviceAliases[s.id] ?? ''}',
  ]);
  return direct > 0 ? direct + 50 : categorySearchScore(query, c) ~/ 4;
}

typedef ServiceSuggestion = ({
  ServiceCategory category,
  ServiceSubcategory? service,
});
List<ServiceSuggestion> serviceSuggestions(
  List<ServiceCategory> catalog,
  String query,
) {
  if (searchText(query).isEmpty) return [];
  final scored = <({ServiceSuggestion value, int score, int order})>[];
  var order = 0;
  for (final c in catalog) {
    final score = categorySearchScore(query, c);
    if (score > 0) {
      scored.add((
        value: (category: c, service: null),
        score: score,
        order: order++,
      ));
    }
    for (final s in c.subcategories) {
      final score = serviceSearchScore(query, c, s);
      if (score > 0) {
        scored.add((
          value: (category: c, service: s),
          score: score,
          order: order++,
        ));
      }
    }
  }
  scored.sort((a, b) {
    final r = b.score.compareTo(a.score);
    return r != 0 ? r : a.order.compareTo(b.order);
  });
  return scored.map((s) => s.value).toList();
}
