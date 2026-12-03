/// Service catalogue models shared by every registration flow.
///
/// The structure mirrors the payload the Sabsudhrega backend catalogue API
/// is expected to return (stable `id`s plus localised names), so the UI can
/// be pointed at the real catalogue without any screen changes.
library;

/// One sub-category inside a [ServiceCategory] (for example "Fan repair").
class ServiceSubcategory {
  const ServiceSubcategory({required this.id, required this.name, this.nameHi});

  /// Stable identifier used for selection and backend payloads.
  final String id;

  /// English display name.
  final String name;

  /// Hindi display name, when the catalogue provides one.
  final String? nameHi;

  /// Returns the name for the given locale code (`en` / `hi`), falling back
  /// to English when no translation is available.
  String localized(String localeCode) =>
      localeCode == 'hi' && nameHi != null && nameHi!.trim().isNotEmpty
      ? nameHi!
      : name;
}

/// A top-level service category (for example "Plumbing") with the
/// sub-categories offered underneath it.
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    this.nameHi,
    this.subcategories = const <ServiceSubcategory>[],
  });

  final String id;
  final String name;
  final String? nameHi;
  final List<ServiceSubcategory> subcategories;

  String localized(String localeCode) =>
      localeCode == 'hi' && nameHi != null && nameHi!.trim().isNotEmpty
      ? nameHi!
      : name;

  ServiceSubcategory? subcategoryById(String id) {
    for (final subcategory in subcategories) {
      if (subcategory.id == id) {
        return subcategory;
      }
    }
    return null;
  }
}
