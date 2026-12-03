import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/company_registration_data.dart';
import 'demo_session_store.dart';

class CompanyRegistrationRecord {
  const CompanyRegistrationRecord({
    required this.accountId,
    required this.companyId,
    required this.data,
    required this.submittedAt,
    required this.idempotencyKey,
  });

  final String accountId;
  final String companyId;
  final CompanyRegistrationData data;
  final DateTime submittedAt;
  final String idempotencyKey;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'accountId': accountId,
    'companyId': companyId,
    'data': data.toJson(),
    'submittedAt': submittedAt.toIso8601String(),
    'idempotencyKey': idempotencyKey,
  };

  factory CompanyRegistrationRecord.fromJson(Map<String, dynamic> json) {
    final data = CompanyRegistrationData.fromJson(
      (json['data'] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{},
    );
    return CompanyRegistrationRecord(
      accountId: json['accountId'] as String? ?? '',
      companyId: json['companyId'] as String? ?? '',
      data: data,
      submittedAt:
          DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      idempotencyKey:
          json['idempotencyKey'] as String? ??
          CompanyRegistrationRepository.idempotencyKeyFor(data),
    );
  }
}

class CompanyRegistrationRepository {
  const CompanyRegistrationRepository();

  static const _key = 'company_registration_records_v1';

  static String idempotencyKeyFor(CompanyRegistrationData data) {
    var hash = 0x811c9dc5;
    for (final unit in jsonEncode(data.toJson()).codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return 'company-registration-${hash.toRadixString(16)}';
  }

  Future<List<CompanyRegistrationRecord>> list() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>)
            CompanyRegistrationRecord.fromJson(item),
      ];
    } on Object {
      return const [];
    }
  }

  Future<CompanyRegistrationRecord> submit(CompanyRegistrationData data) async {
    if (data.company.registeredName.trim().length < 2 ||
        data.authorizedPerson.fullName.trim().length < 2) {
      throw ArgumentError('Company registration details are incomplete');
    }
    final records = await list();
    final key = idempotencyKeyFor(data);
    final existing = records.where((record) => record.idempotencyKey == key);
    if (existing.isNotEmpty) {
      final record = existing.first;
      await DemoSessionStore.registerCompany(
        accountId: record.accountId,
        data: record.data,
      );
      return record;
    }
    final mobile = (data.authorizedPerson.verifiedMobile ?? '').trim();
    final email = (data.authorizedPerson.verifiedEmail ?? '').trim();
    final duplicate = records.where(
      (record) =>
          mobile.isNotEmpty &&
              record.data.authorizedPerson.verifiedMobile == mobile ||
          email.isNotEmpty &&
              record.data.authorizedPerson.verifiedEmail == email,
    );
    if (duplicate.isNotEmpty) {
      final record = duplicate.first;
      await DemoSessionStore.registerCompany(
        accountId: record.accountId,
        data: record.data,
      );
      return record;
    }
    final stamp = DateTime.now().toUtc();
    final id = stamp.microsecondsSinceEpoch.toString();
    final record = CompanyRegistrationRecord(
      accountId: 'local-company-$id',
      companyId: 'local-company-$id',
      data: data,
      submittedAt: stamp,
      idempotencyKey: key,
    );
    await _write([...records, record]);
    await DemoSessionStore.registerCompany(
      accountId: record.accountId,
      data: data,
    );
    return record;
  }

  Future<CompanyRegistrationRecord?> byAccount(String accountId) async =>
      (await list())
          .where((record) => record.accountId == accountId)
          .firstOrNull;

  Future<void> _write(List<CompanyRegistrationRecord> records) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(records.map((record) => record.toJson()).toList()),
    );
  }
}
