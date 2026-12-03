import 'dart:convert';

enum ContractStatus {
  draft,
  sentForApproval,
  underReview,
  changesRequested,
  accepted,
  active,
  expiringSoon,
  expired,
  renewed,
  terminated,
}

enum InvoiceStatus { draft, issued, partiallyPaid, paid, overdue, credited }

enum WorkOrderStatus {
  assigned,
  accepted,
  travelling,
  checkedIn,
  inProgress,
  awaitingCustomer,
  completed,
  disputed,
  revisitRequired,
  corrected,
}

enum ApprovalDecision { pending, accepted, rejected, changesRequested }

class GstConfig {
  const GstConfig({
    required this.supplierRegistered,
    required this.transactionType,
    required this.placeOfSupply,
    required this.supplierStateCode,
    required this.recipientStateCode,
    this.ratePercent = 18,
    this.reverseCharge = false,
    this.exempt = false,
  });

  final bool supplierRegistered;
  final String transactionType;
  final String placeOfSupply;
  final String supplierStateCode;
  final String recipientStateCode;
  final double ratePercent;
  final bool reverseCharge;
  final bool exempt;

  bool get interstate => supplierStateCode != recipientStateCode;
  bool get applies => supplierRegistered && !reverseCharge && !exempt;
}

class TaxBreakdown {
  const TaxBreakdown({
    required this.taxableValue,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.total,
  });

  final double taxableValue;
  final double cgst;
  final double sgst;
  final double igst;
  final double total;

  double get grandTotal => taxableValue + total;
}

class DemoOperationSnapshot {
  const DemoOperationSnapshot({
    required this.version,
    required this.contracts,
    required this.approvals,
    required this.workOrders,
    required this.workReports,
    required this.invoices,
    required this.receipts,
    required this.renewalReminders,
    required this.notifications,
    required this.emailOutbox,
    required this.auditEvents,
    required this.documentVersions,
  });

  final int version;
  final List<Map<String, dynamic>> contracts;
  final List<Map<String, dynamic>> approvals;
  final List<Map<String, dynamic>> workOrders;
  final List<Map<String, dynamic>> workReports;
  final List<Map<String, dynamic>> invoices;
  final List<Map<String, dynamic>> receipts;
  final List<Map<String, dynamic>> renewalReminders;
  final List<Map<String, dynamic>> notifications;
  final List<Map<String, dynamic>> emailOutbox;
  final List<Map<String, dynamic>> auditEvents;
  final List<Map<String, dynamic>> documentVersions;

  Map<String, dynamic> toJson() => {
    'version': version,
    'contracts': contracts,
    'approvals': approvals,
    'workOrders': workOrders,
    'workReports': workReports,
    'invoices': invoices,
    'receipts': receipts,
    'renewalReminders': renewalReminders,
    'notifications': notifications,
    'emailOutbox': emailOutbox,
    'auditEvents': auditEvents,
    'documentVersions': documentVersions,
  };

  String encode() => jsonEncode(toJson());

  factory DemoOperationSnapshot.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> read(String key) =>
        (json[key] as List<dynamic>? ?? const <dynamic>[])
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(growable: false);
    return DemoOperationSnapshot(
      version: json['version'] as int? ?? 1,
      contracts: read('contracts'),
      approvals: read('approvals'),
      workOrders: read('workOrders'),
      workReports: read('workReports'),
      invoices: read('invoices'),
      receipts: read('receipts'),
      renewalReminders: read('renewalReminders'),
      notifications: read('notifications'),
      emailOutbox: read('emailOutbox'),
      auditEvents: read('auditEvents'),
      documentVersions: read('documentVersions'),
    );
  }

  Map<String, int> get counts => {
    'contracts': contracts.length,
    'approvals': approvals.length,
    'workOrders': workOrders.length,
    'workReports': workReports.length,
    'invoices': invoices.length,
    'receipts': receipts.length,
    'renewalReminders': renewalReminders.length,
    'notifications': notifications.length,
    'emailOutbox': emailOutbox.length,
    'auditEvents': auditEvents.length,
    'documentVersions': documentVersions.length,
  };
}

class GstCalculator {
  const GstCalculator._();

  static TaxBreakdown calculate({
    required double unitPrice,
    required double quantity,
    required double discount,
    required GstConfig config,
  }) {
    final taxable = _round(
      (unitPrice * quantity - discount).clamp(0, double.infinity),
    );
    if (!config.applies) {
      return TaxBreakdown(
        taxableValue: taxable,
        cgst: 0,
        sgst: 0,
        igst: 0,
        total: 0,
      );
    }
    final tax = _round(taxable * config.ratePercent / 100);
    if (config.interstate) {
      return TaxBreakdown(
        taxableValue: taxable,
        cgst: 0,
        sgst: 0,
        igst: tax,
        total: tax,
      );
    }
    final half = _round(tax / 2);
    return TaxBreakdown(
      taxableValue: taxable,
      cgst: half,
      sgst: _round(tax - half),
      igst: 0,
      total: tax,
    );
  }

  static double _round(double value) => (value * 100).roundToDouble() / 100;
}
