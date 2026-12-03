import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_discovery_models.dart';

import 'dart:convert';

import '../../auth/data/demo_session_store.dart';

import 'package:shared_preferences/shared_preferences.dart';

abstract class SavedProfessionalsRepository {
  Future<List<CustomerProfessional>> loadSaved();
  Future<void> save(String professionalId);
  Future<void> remove(String professionalId);
  void close() {}
}

class DemoSavedProfessionalsRepository implements SavedProfessionalsRepository {
  const DemoSavedProfessionalsRepository();

  @override
  Future<List<CustomerProfessional>> loadSaved() async {
    final all = await const DemoCustomerDiscoveryRepository()
        .loadRecommendedProfessionals();
    final preferences = await SharedPreferences.getInstance().timeout(
      const Duration(milliseconds: 250),
      onTimeout: () => throw StateError('Local preferences unavailable'),
    );
    final raw = preferences.getString(await _key());
    final ids = raw == null ? <String>{} : _decodeIds(raw);
    return all.where((professional) => ids.contains(professional.id)).toList();
  }

  static Future<String> _key() async {
    final owner = (await DemoSessionStore.load())?.id;
    return 'customer_saved_professional_ids:${owner ?? 'guest'}';
  }

  @override
  Future<void> save(String professionalId) async {
    final preferences = await SharedPreferences.getInstance();
    final key = await _key();
    final raw = preferences.getString(key);
    final ids = raw == null
        ? (await loadSaved()).map((professional) => professional.id).toSet()
        : _decodeIds(raw);
    ids.add(professionalId);
    await preferences.setString(key, jsonEncode(ids.toList()));
  }

  @override
  Future<void> remove(String professionalId) async {
    final preferences = await SharedPreferences.getInstance();
    final key = await _key();
    final raw = preferences.getString(key);
    final ids = raw == null
        ? (await loadSaved()).map((professional) => professional.id).toSet()
        : _decodeIds(raw);
    ids.remove(professionalId);
    await preferences.setString(key, jsonEncode(ids.toList()));
  }

  @override
  void close() {}

  static Set<String> _decodeIds(String raw) {
    try {
      final value = jsonDecode(raw);
      return value is List
          ? value
                .whereType<String>()
                .where((id) => id.trim().isNotEmpty)
                .toSet()
          : <String>{};
    } on Object {
      return <String>{};
    }
  }
}
