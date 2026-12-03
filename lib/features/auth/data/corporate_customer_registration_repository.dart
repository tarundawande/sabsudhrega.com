import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/corporate_customer_registration_data.dart';
import 'demo_session_store.dart';

class CorporateCustomerRegistrationRecord {
  const CorporateCustomerRegistrationRecord({
    required this.accountId,
    required this.data,
    required this.submittedAt,
    required this.idempotencyKey,
  });

  final String accountId;
  final CorporateCustomerRegistrationData data;
  final DateTime submittedAt;
  final String idempotencyKey;

  Map<String, dynamic> toJson() => {
    'accountId': accountId,
    'data': data.toJson(),
    'submittedAt': submittedAt.toIso8601String(),
    'idempotencyKey': idempotencyKey,
  };

  factory CorporateCustomerRegistrationRecord.fromJson(
    Map<String, dynamic> json,
  ) => CorporateCustomerRegistrationRecord(
    accountId: json['accountId'] as String? ?? '',
    data: CorporateCustomerRegistrationData.fromJson(
      (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    submittedAt:
        DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    idempotencyKey: json['idempotencyKey'] as String? ?? '',
  );
}

class CorporateCustomerRegistrationRepository {
  const CorporateCustomerRegistrationRepository();

  static const _key = 'corporate_customer_registration_records_v1';

  static String idempotencyKeyFor(CorporateCustomerRegistrationData data) {
    var hash = 0x811c9dc5;
    for (final unit in jsonEncode(data.toJson()).codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return 'corporate-registration-${hash.toRadixString(16)}';
  }

  Future<List<CorporateCustomerRegistrationRecord>> list() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>)
            CorporateCustomerRegistrationRecord.fromJson(item),
      ];
    } on Object {
      return const [];
    }
  }

  Future<CorporateCustomerRegistrationRecord> submit(
    CorporateCustomerRegistrationData data,
  ) async {
    if (data.company.registeredName.trim().length < 2 ||
        data.authorizedPerson.fullName.trim().length < 2 ||
        data.branches.isEmpty) {
      throw ArgumentError('Incomplete corporate registration');
    }
    final records = await list();
    final key = idempotencyKeyFor(data);
    final existing = records.where((record) => record.idempotencyKey == key);
    if (existing.isNotEmpty) {
      final record = existing.first;
      await DemoSessionStore.registerCorporate(
        accountId: record.accountId,
        data: record.data,
      );
      return record;
    }
    final stamp = DateTime.now().toUtc();
    final record = CorporateCustomerRegistrationRecord(
      accountId: 'local-corporate-${stamp.microsecondsSinceEpoch}',
      data: data,
      submittedAt: stamp,
      idempotencyKey: key,
    );
    await SharedPreferences.getInstance().then(
      (preferences) => preferences.setString(
        _key,
        jsonEncode([...records, record].map((item) => item.toJson()).toList()),
      ),
    );
    await DemoSessionStore.registerCorporate(
      accountId: record.accountId,
      data: data,
    );
    return record;
  }

  Future<CorporateCustomerRegistrationRecord?> byAccount(
    String accountId,
  ) async => (await list())
      .where((record) => record.accountId == accountId)
      .firstOrNull;
}
