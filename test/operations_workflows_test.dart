import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/operations/data/document_pdf_service.dart';
import 'package:sabsudhrega_frontend/features/operations/data/operations_repository.dart';
import 'package:sabsudhrega_frontend/features/operations/domain/operations_models.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('operation seed has required document counts and linked IDs', () async {
    final repository = OperationsRepository();
    final data = await repository.reset();
    expect(data.counts['contracts'], 100);
    expect(data.counts['approvals'], 100);
    expect(data.counts['workOrders'], 300);
    expect(data.counts['workReports'], 150);
    expect(data.counts['invoices'], 200);
    expect(data.counts['receipts'], 150);
    expect(data.counts['renewalReminders'], 100);
    expect(data.counts['notifications'], 200);
    final contractIds = data.contracts.map((item) => item['id']).toSet();
    final invoiceIds = data.invoices.map((item) => item['id']).toSet();
    expect(
      data.approvals.every((item) => contractIds.contains(item['contractId'])),
      true,
    );
    expect(
      data.receipts.every((item) => invoiceIds.contains(item['invoiceId'])),
      true,
    );
  });

  test(
    'contract transitions enforce workflow and append audit/version records',
    () async {
      final repository = OperationsRepository();
      final initial = await repository.reset();
      final updated = await repository.transitionContract(
        'contract-1',
        ContractStatus.sentForApproval,
        actor: 'Demo Company Admin',
      );
      expect(updated.contracts.first['status'], 'sentForApproval');
      expect(
        updated.auditEvents.length,
        greaterThan(initial.auditEvents.length),
      );
      expect(
        updated.documentVersions.length,
        greaterThan(initial.documentVersions.length),
      );
      expect(
        () => repository.transitionContract(
          'contract-1',
          ContractStatus.active,
          actor: 'Demo Company Admin',
        ),
        throwsStateError,
      );
    },
  );

  test('GST calculator handles registered intra/interstate and unregistered suppliers', () {
    const intra = GstConfig(
      supplierRegistered: true,
      transactionType: 'B2B',
      placeOfSupply: 'Maharashtra',
      supplierStateCode: '27',
      recipientStateCode: '27',
    );
    const interstate = GstConfig(
      supplierRegistered: true,
      transactionType: 'B2B',
      placeOfSupply: 'Karnataka',
      supplierStateCode: '27',
      recipientStateCode: '29',
    );
    const unregistered = GstConfig(
      supplierRegistered: false,
      transactionType: 'B2C',
      placeOfSupply: 'Maharashtra',
      supplierStateCode: '27',
      recipientStateCode: '27',
    );
    final local = GstCalculator.calculate(
      unitPrice: 1000,
      quantity: 2,
      discount: 50,
      config: intra,
    );
    final outside = GstCalculator.calculate(
      unitPrice: 1000,
      quantity: 2,
      discount: 50,
      config: interstate,
    );
    final noTax = GstCalculator.calculate(
      unitPrice: 1000,
      quantity: 2,
      discount: 50,
      config: unregistered,
    );
    expect(local.taxableValue, 1950);
    expect(local.cgst, 175.5);
    expect(local.sgst, 175.5);
    expect(outside.igst, 351);
    expect(noTax.total, 0);
    expect(noTax.grandTotal, 1950);
  });

  test('work status and payment receipt are separate actions', () async {
    final repository = OperationsRepository(accountRole: 'technician');
    await repository.reset();
    final accepted = await repository.updateWorkOrder(
      'work-order-1',
      WorkOrderStatus.accepted,
      actor: 'Demo Technician',
    );
    expect(accepted.workOrders.first['status'], 'accepted');
    final withReceipt = await repository.recordPayment(
      invoiceId: 'invoice-1',
      amount: 1200,
      method: 'Demo UPI',
    );
    expect(withReceipt.receipts.length, 151);
    expect(repository.can('issueInvoice'), false);
    expect(repository.can('submitReport'), true);
  });

  test('operations records are isolated by role and account scope', () async {
    final technicianA = OperationsRepository(
      accountRole: 'technician',
      accountId: 'tech-a',
    );
    final technicianB = OperationsRepository(
      accountRole: 'technician',
      accountId: 'tech-b',
    );
    await technicianA.reset();
    await technicianB.reset();

    final updated = await technicianA.updateWorkOrder(
      'work-order-1',
      WorkOrderStatus.accepted,
      actor: 'tech-a',
    );
    expect(updated.workOrders.first['status'], 'accepted');
    expect(
      (await technicianB.load()).workOrders.first['status'],
      isNot('accepted'),
    );
  });

  test('PDF templates return non-empty sample documents', () async {
    final repository = OperationsRepository();
    final data = await repository.load();
    final contractPdf = await DocumentPdfService.contract(data.contracts.first);
    final invoicePdf = await DocumentPdfService.invoice(data.invoices.first);
    final reportPdf = await DocumentPdfService.workReport(
      data.workReports.first,
    );
    final receiptPdf = await DocumentPdfService.receipt(data.receipts.first);
    final documentPdf = await DocumentPdfService.documentVersion(
      data.documentVersions.first,
    );
    expect(contractPdf.length, greaterThan(1000));
    expect(invoicePdf.length, greaterThan(1000));
    expect(reportPdf.length, greaterThan(1000));
    expect(receiptPdf.length, greaterThan(1000));
    expect(documentPdf.length, greaterThan(1000));
  });

  test(
    'Hindi PDF templates embed Unicode-compatible document output',
    () async {
      final repository = OperationsRepository();
      final data = await repository.load();
      final pdfs = await Future.wait([
        DocumentPdfService.contract(data.contracts.first, localeCode: 'hi'),
        DocumentPdfService.invoice(data.invoices.first, localeCode: 'hi'),
        DocumentPdfService.workReport(data.workReports.first, localeCode: 'hi'),
        DocumentPdfService.receipt(data.receipts.first, localeCode: 'hi'),
      ]);
      for (final pdf in pdfs) {
        expect(pdf.length, greaterThan(1000));
      }
    },
  );
}
