import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'operations_demo_generator.dart';
import '../domain/operations_models.dart';

class OperationsRepository {
  OperationsRepository({this.accountRole = 'demo', this.accountId = 'demo'})
    : _memory = null;

  static const _keyPrefix = 'sabsudhrega_operations_demo_v1:';
  static final Map<String, DemoOperationSnapshot> _sharedMemory = {};

  final String accountRole;
  final String accountId;
  DemoOperationSnapshot? _memory;

  String get _key => '$_keyPrefix$accountRole:$accountId';
  String get _scope => '$accountRole:$accountId';

  DemoOperationSnapshot get snapshot {
    return _memory ??= OperationsDemoGenerator.generate();
  }

  Future<DemoOperationSnapshot> load() async {
    if (_memory != null) return _memory!;
    final shared = _sharedMemory[_scope];
    if (shared != null) {
      _memory = shared;
      return _memory!;
    }
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key);
    if (encoded != null) {
      try {
        final stored = DemoOperationSnapshot.fromJson(
          jsonDecode(encoded) as Map<String, dynamic>,
        );
        if (stored.version == OperationsDemoGenerator.version &&
            _hasExpectedCounts(stored)) {
          _memory = stored;
          _sharedMemory[_scope] = stored;
          return stored;
        }
      } on Object {
        // Corrupt demo documents are regenerated without touching other keys.
      }
    }
    final generated = OperationsDemoGenerator.generate();
    await preferences.setString(_key, generated.encode());
    _memory = generated;
    _sharedMemory[_scope] = generated;
    return generated;
  }

  Future<DemoOperationSnapshot> reset() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
    _memory = null;
    _sharedMemory.remove(_scope);
    return load();
  }

  Future<DemoOperationSnapshot> transitionContract(
    String contractId,
    ContractStatus next, {
    required String actor,
    String comment = 'Demo transition',
  }) async {
    final current = await load();
    final contracts = current.contracts
        .map((contract) => Map<String, dynamic>.from(contract))
        .toList();
    final index = contracts.indexWhere((item) => item['id'] == contractId);
    if (index < 0) throw StateError('Contract not found: $contractId');
    final previous = contracts[index]['status'] as String;
    if (!_allowedContractTransition(previous, next.name)) {
      throw StateError('Cannot transition $previous to ${next.name}');
    }
    contracts[index]['status'] = next.name;
    contracts[index]['updatedAt'] = '2026-03-20T10:00:00';
    final audit = [
      ...current.auditEvents,
      {
        'id': 'audit-local-${DateTime.now().microsecondsSinceEpoch}',
        'entityType': 'contract',
        'entityId': contractId,
        'action': 'Status: $previous -> ${next.name}',
        'actor': actor,
        'comment': comment,
        'at': DateTime.now().toIso8601String(),
        'isDemo': true,
      },
    ];
    final versions = [
      ...current.documentVersions,
      {
        'id': 'document-version-local-${DateTime.now().microsecondsSinceEpoch}',
        'documentId': contractId,
        'version': contracts[index]['documentVersion'] =
            ((contracts[index]['documentVersion'] as int?) ?? 1) + 1,
        'fileName': '${contracts[index]['contractNumber']}.pdf',
        'createdAt': DateTime.now().toIso8601String(),
        'isDemo': true,
      },
    ];
    return _save(
      DemoOperationSnapshot(
        version: current.version,
        contracts: contracts,
        approvals: current.approvals,
        workOrders: current.workOrders,
        workReports: current.workReports,
        invoices: current.invoices,
        receipts: current.receipts,
        renewalReminders: current.renewalReminders,
        notifications: current.notifications,
        emailOutbox: current.emailOutbox,
        auditEvents: audit,
        documentVersions: versions,
      ),
    );
  }

  Future<DemoOperationSnapshot> updateWorkOrder(
    String workOrderId,
    WorkOrderStatus next, {
    required String actor,
  }) async {
    final current = await load();
    final orders = current.workOrders
        .map((order) => Map<String, dynamic>.from(order))
        .toList();
    final index = orders.indexWhere((item) => item['id'] == workOrderId);
    if (index < 0) throw StateError('Work order not found: $workOrderId');
    final previous = orders[index]['status'] as String;
    if (!_allowedWorkTransition(previous, next.name)) {
      throw StateError('Cannot transition $previous to ${next.name}');
    }
    orders[index]['status'] = next.name;
    orders[index]['updatedAt'] = DateTime.now().toIso8601String();
    final notifications = [
      ...current.notifications,
      {
        'id': 'notification-local-${DateTime.now().microsecondsSinceEpoch}',
        'recipientId': orders[index]['customerId'],
        'type': 'Work order update',
        'referenceId': workOrderId,
        'read': false,
        'message': 'Demo work order is now ${next.name}.',
        'isDemo': true,
      },
    ];
    return _save(
      DemoOperationSnapshot(
        version: current.version,
        contracts: current.contracts,
        approvals: current.approvals,
        workOrders: orders,
        workReports: current.workReports,
        invoices: current.invoices,
        receipts: current.receipts,
        renewalReminders: current.renewalReminders,
        notifications: notifications,
        emailOutbox: current.emailOutbox,
        auditEvents: current.auditEvents,
        documentVersions: current.documentVersions,
      ),
    );
  }

  Future<DemoOperationSnapshot> enqueueEmail({
    required String template,
    required String recipient,
    required String referenceId,
    String? attachment,
  }) async {
    final current = await load();
    final emails = [
      ...current.emailOutbox,
      {
        'id': 'email-local-${DateTime.now().microsecondsSinceEpoch}',
        'template': template,
        'to': recipient,
        'referenceId': referenceId,
        'status': 'Queued in local demo outbox',
        'attachment': attachment,
        'isDemo': true,
      },
    ];
    return _save(_copy(current, emailOutbox: emails));
  }

  Future<DemoOperationSnapshot> recordPayment({
    required String invoiceId,
    required double amount,
    required String method,
  }) async {
    final current = await load();
    final receipts = [
      ...current.receipts,
      {
        'id': 'receipt-local-${DateTime.now().microsecondsSinceEpoch}',
        'receiptNumber': 'RCPT-DEMO-LOCAL-${current.receipts.length + 1}',
        'invoiceId': invoiceId,
        'amountInr': amount,
        'paidOn': DateTime.now().toIso8601String(),
        'method': method,
        'status': 'Recorded in demo ledger; not a payment confirmation.',
        'isDemo': true,
      },
    ];
    return _save(_copy(current, receipts: receipts));
  }

  bool can(String action) {
    if (accountRole == 'company') {
      return {
        'createContract',
        'issueInvoice',
        'assignTechnician',
        'recordPayment',
      }.contains(action);
    }
    if (accountRole == 'corporate') {
      return {
        'approveContract',
        'requestChanges',
        'rejectContract',
        'approveReport',
      }.contains(action);
    }
    if (accountRole == 'technician') {
      return {'acceptJob', 'submitReport', 'uploadPhotos'}.contains(action);
    }
    return {'view', 'requestCorrection', 'raiseDispute'}.contains(action);
  }

  Future<DemoOperationSnapshot> _save(DemoOperationSnapshot next) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, next.encode());
    _memory = next;
    _sharedMemory[_scope] = next;
    return next;
  }

  DemoOperationSnapshot _copy(
    DemoOperationSnapshot current, {
    List<Map<String, dynamic>>? receipts,
    List<Map<String, dynamic>>? emailOutbox,
  }) {
    return DemoOperationSnapshot(
      version: current.version,
      contracts: current.contracts,
      approvals: current.approvals,
      workOrders: current.workOrders,
      workReports: current.workReports,
      invoices: current.invoices,
      receipts: receipts ?? current.receipts,
      renewalReminders: current.renewalReminders,
      notifications: current.notifications,
      emailOutbox: emailOutbox ?? current.emailOutbox,
      auditEvents: current.auditEvents,
      documentVersions: current.documentVersions,
    );
  }

  bool _hasExpectedCounts(DemoOperationSnapshot data) {
    final counts = data.counts;
    return counts['contracts'] == 100 &&
        counts['approvals'] == 100 &&
        counts['workOrders'] == 300 &&
        counts['workReports'] == 150 &&
        counts['invoices'] == 200 &&
        counts['receipts'] == 150 &&
        counts['renewalReminders'] == 100 &&
        counts['notifications'] == 200;
  }

  bool _allowedContractTransition(String from, String to) {
    const transitions = <String, Set<String>>{
      'draft': {'sentForApproval'},
      'sentForApproval': {
        'underReview',
        'changesRequested',
        'accepted',
        'terminated',
      },
      'underReview': {'changesRequested', 'accepted'},
      'changesRequested': {'sentForApproval', 'draft'},
      'accepted': {'active', 'terminated'},
      'active': {'expiringSoon', 'terminated', 'renewed'},
      'expiringSoon': {'renewed', 'expired', 'terminated'},
      'expired': {'renewed', 'terminated'},
      'renewed': {'active', 'terminated'},
      'terminated': <String>{},
    };
    return transitions[from]?.contains(to) ?? false;
  }

  bool _allowedWorkTransition(String from, String to) {
    const transitions = <String, Set<String>>{
      'assigned': {'accepted'},
      'accepted': {'travelling', 'revisitRequired'},
      'travelling': {'checkedIn'},
      'checkedIn': {'inProgress'},
      'inProgress': {
        'awaitingCustomer',
        'completed',
        'disputed',
        'revisitRequired',
      },
      'awaitingCustomer': {'completed', 'disputed', 'revisitRequired'},
      'completed': {'corrected', 'revisitRequired'},
      'disputed': {'revisitRequired', 'corrected'},
      'revisitRequired': {'accepted', 'travelling'},
      'corrected': <String>{},
    };
    return transitions[from]?.contains(to) ?? false;
  }
}
