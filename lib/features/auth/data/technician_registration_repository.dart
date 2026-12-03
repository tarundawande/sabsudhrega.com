import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'demo_session_store.dart';
import '../domain/technician_registration_data.dart';

class TechnicianRegistrationRecord {
  const TechnicianRegistrationRecord({
    required this.accountId,
    required this.providerId,
    required this.data,
    required this.submittedAt,
    required this.idempotencyKey,
    this.status = KycStatus.pending,
    this.rejectionReason,
    this.resubmissionCount = 0,
  });

  final String accountId;
  final String providerId;
  final TechnicianRegistrationData data;
  final DateTime submittedAt;
  final String idempotencyKey;
  final KycStatus status;
  final String? rejectionReason;
  final int resubmissionCount;

  TechnicianRegistrationRecord copyWith({
    TechnicianRegistrationData? data,
    KycStatus? status,
    String? rejectionReason,
    bool clearRejection = false,
    int? resubmissionCount,
  }) => TechnicianRegistrationRecord(
    accountId: accountId,
    providerId: providerId,
    data: data ?? this.data,
    submittedAt: submittedAt,
    idempotencyKey: idempotencyKey,
    status: status ?? this.status,
    rejectionReason: clearRejection
        ? null
        : (rejectionReason ?? this.rejectionReason),
    resubmissionCount: resubmissionCount ?? this.resubmissionCount,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'accountId': accountId,
    'providerId': providerId,
    'data': data.toJson(),
    'submittedAt': submittedAt.toIso8601String(),
    'idempotencyKey': idempotencyKey,
    'status': status.name,
    'rejectionReason': rejectionReason,
    'resubmissionCount': resubmissionCount,
  };

  factory TechnicianRegistrationRecord.fromJson(Map<String, dynamic> json) {
    final data = TechnicianRegistrationData.fromJson(
      (json['data'] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{},
    );
    return TechnicianRegistrationRecord(
      accountId: json['accountId'] as String? ?? '',
      providerId: json['providerId'] as String? ?? '',
      data: data,
      submittedAt:
          DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      idempotencyKey:
          json['idempotencyKey'] as String? ??
          TechnicianRegistrationRepository.idempotencyKeyFor(data),
      status: KycStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => KycStatus.pending,
      ),
      rejectionReason: json['rejectionReason'] as String?,
      resubmissionCount: json['resubmissionCount'] as int? ?? 0,
    );
  }
}

class TechnicianRegistrationRepository {
  const TechnicianRegistrationRepository();

  static const _key = 'technician_registration_records_v1';

  static String idempotencyKeyFor(TechnicianRegistrationData data) {
    var hash = 0x811c9dc5;
    for (final unit in jsonEncode(data.toJson()).codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return 'technician-registration-${hash.toRadixString(16)}';
  }

  Future<List<TechnicianRegistrationRecord>> list() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>)
            TechnicianRegistrationRecord.fromJson(item),
      ];
    } on Object {
      return const [];
    }
  }

  Future<TechnicianRegistrationRecord> submit(
    TechnicianRegistrationData data,
  ) async {
    if (data.fullName.trim().length < 2) {
      throw ArgumentError('Technician name is required');
    }
    final records = await list();
    final idempotencyKey = idempotencyKeyFor(data);
    final byPayload = records.where(
      (record) => record.idempotencyKey == idempotencyKey,
    );
    if (byPayload.isNotEmpty) {
      final record = byPayload.first;
      await DemoSessionStore.registerTechnician(
        accountId: record.accountId,
        data: record.data,
      );
      return record;
    }
    final duplicate = records.where(
      (record) =>
          (data.verifiedMobile?.isNotEmpty == true &&
              record.data.verifiedMobile == data.verifiedMobile) ||
          (data.verifiedEmail?.isNotEmpty == true &&
              record.data.verifiedEmail == data.verifiedEmail),
    );
    if (duplicate.isNotEmpty) {
      final record = duplicate.first;
      await DemoSessionStore.registerTechnician(
        accountId: record.accountId,
        data: record.data,
      );
      return record;
    }
    final stamp = DateTime.now().toUtc();
    final id = stamp.microsecondsSinceEpoch.toString();
    final record = TechnicianRegistrationRecord(
      accountId: 'local-technician-$id',
      providerId: 'local-provider-$id',
      data: data,
      submittedAt: stamp,
      idempotencyKey: idempotencyKey,
    );
    await _write([...records, record]);
    await DemoSessionStore.registerTechnician(
      accountId: record.accountId,
      data: data,
    );
    return record;
  }

  Future<TechnicianRegistrationRecord?> byAccount(String accountId) async =>
      (await list())
          .where((record) => record.accountId == accountId)
          .firstOrNull;

  Future<TechnicianRegistrationRecord> reject(
    String accountId,
    String reason,
  ) async {
    final record = await _required(accountId);
    final updated = record.copyWith(
      status: KycStatus.rejected,
      rejectionReason: reason.trim().isEmpty
          ? 'Demo review requires changes.'
          : reason.trim(),
    );
    return _replace(updated);
  }

  Future<TechnicianRegistrationRecord> verify(String accountId) async {
    final record = await _required(accountId);
    return _replace(
      record.copyWith(status: KycStatus.verified, clearRejection: true),
    );
  }

  Future<TechnicianRegistrationRecord> resubmit(String accountId) async {
    final record = await _required(accountId);
    return _replace(
      record.copyWith(
        status: KycStatus.pending,
        clearRejection: true,
        resubmissionCount: record.resubmissionCount + 1,
      ),
    );
  }

  Future<TechnicianRegistrationRecord> _required(String accountId) async =>
      (await byAccount(accountId)) ??
      (throw StateError('Registration not found'));

  Future<TechnicianRegistrationRecord> _replace(
    TechnicianRegistrationRecord updated,
  ) async {
    final records = await list();
    final index = records.indexWhere(
      (record) => record.accountId == updated.accountId,
    );
    if (index < 0) throw StateError('Registration not found');
    records[index] = updated;
    await _write(records);
    return updated;
  }

  Future<void> _write(List<TechnicianRegistrationRecord> records) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(records.map((record) => record.toJson()).toList()),
    );
  }
}
