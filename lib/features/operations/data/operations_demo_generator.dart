import 'package:sabsudhrega_frontend/features/demo_data/demo_data_store.dart';
import 'package:sabsudhrega_frontend/features/operations/domain/operations_models.dart';

class OperationsDemoGenerator {
  const OperationsDemoGenerator._();

  static const version = 1;

  static DemoOperationSnapshot generate() {
    final marketplace = DemoDataStore.snapshot;
    final contracts = List.generate(100, (index) {
      final companyId = 'company-${index % 60 + 1}';
      final corporateId = 'corporate-${index % 30 + 1}';
      final status =
          ContractStatus.values[index % ContractStatus.values.length].name;
      return {
        'id': 'contract-${index + 1}',
        'contractNumber': 'AMC-DEMO-${(index + 1).toString().padLeft(4, '0')}',
        'proposalNumber': 'PROP-DEMO-${(index + 1).toString().padLeft(4, '0')}',
        'providerId': companyId,
        'clientId': corporateId,
        'providerName': marketplace.companies[index % 60]['name'],
        'clientName': marketplace.corporates[index % 30]['name'],
        'contactPerson': marketplace.customers[index % 100]['name'],
        'providerAddress':
            'Demo Provider Estate, ${marketplace.companies[index % 60]['city']}',
        'clientAddress': marketplace.corporates[index % 30]['city'],
        'gstin': 'DEMO-GST-${(index + 1).toString().padLeft(5, '0')}',
        'pan': 'DEMO-PAN-${(index + 1).toString().padLeft(5, '0')}',
        'title':
            '${['Comprehensive', 'Non-Comprehensive', 'Customized'][index % 3]} Facility AMC',
        'description':
            'Fictional annual maintenance coverage for demo review only.',
        'type': ['Comprehensive', 'Non-Comprehensive', 'Customized'][index % 3],
        'startDate': '2026-01-01',
        'endDate': '2026-12-31',
        'durationMonths': 12,
        'branches': [
          'Mumbai HQ',
          'Pune Branch',
          'Bengaluru Office',
        ].take(index % 3 + 1).toList(),
        'equipment': [
          {
            'name': 'HVAC Unit ${index + 1}',
            'serial': 'DEMO-SERIAL-${index + 1}',
          },
          {
            'name': 'Electrical Panel ${index + 1}',
            'serial': 'DEMO-PANEL-${index + 1}',
          },
        ],
        'includedServices': [
          'Preventive maintenance',
          'Breakdown support',
          'Demo service reports',
        ],
        'excludedServices': [
          'Civil alterations',
          'Third-party replacement parts',
        ],
        'frequency': index % 2 == 0 ? 'Monthly' : 'Quarterly',
        'includedVisits': 4 + index % 9,
        'breakdownTerms': 'Remote triage and scheduled site visit.',
        'responseSlaHours': 4 + index % 8,
        'resolutionSlaHours': 24 + index % 48,
        'emergencySupport': index % 2 == 0,
        'sparePartsCoverage': index % 3 == 0 ? 'Included' : 'Excluded',
        'labourCoverage': 'Included during service hours',
        'baseAmountInr': 24000 + (index % 12) * 5000,
        'taxRate': 18.0,
        'paymentMilestones': ['50% on acceptance', '50% after first visit'],
        'renewalTerms': 'Renewal reminder 60 days before end date.',
        'cancellationTerms': '30-day written notice for demo terms.',
        'additionalTerms':
            'All content is SAMPLE / DEMO and not legally binding.',
        'attachments': ['sample-scope-annexure.pdf'],
        'status': status,
        'createdAt': '2026-01-${index % 27 + 1}',
        'updatedAt': '2026-02-${index % 27 + 1}',
        'isDemo': true,
      };
    });
    final approvals = List.generate(100, (index) {
      final decision =
          ApprovalDecision.values[index % ApprovalDecision.values.length].name;
      return {
        'id': 'approval-${index + 1}',
        'contractId': 'contract-${index + 1}',
        'approverName': marketplace.customers[index % 100]['name'],
        'approverRole': index % 2 == 0
            ? 'Facilities Manager'
            : 'Finance Approver',
        'decision': decision,
        'comment': decision == 'changesRequested'
            ? 'Please clarify visit schedule.'
            : 'Demo decision only.',
        'decidedAt': '2026-02-${index % 27 + 1}T10:30:00',
        'isDemo': true,
      };
    });
    final workOrders = List.generate(300, (index) {
      final status =
          WorkOrderStatus.values[index % WorkOrderStatus.values.length].name;
      return {
        'id': 'work-order-${index + 1}',
        'workOrderNumber': 'WO-DEMO-${(index + 1).toString().padLeft(4, '0')}',
        'serviceRequestId': 'request-${index % 250 + 1}',
        'contractId': index % 2 == 0 ? 'contract-${index % 100 + 1}' : null,
        'customerId': 'customer-${index % 100 + 1}',
        'providerId': 'company-${index % 60 + 1}',
        'technicianId': 'technician-${index % 150 + 1}',
        'location': marketplace.customers[index % 100]['address'],
        'category': marketplace.categories[index % 40]['name'],
        'problem':
            'Demo ${marketplace.categories[index % 40]['name']} inspection request.',
        'scheduledAt': '2026-03-${index % 27 + 1}T09:00:00',
        'status': status,
        'demoNote': 'Simulated job. No technician has been contacted.',
        'isDemo': true,
      };
    });
    final workReports = List.generate(150, (index) {
      return {
        'id': 'work-report-${index + 1}',
        'workOrderId': 'work-order-${index + 1}',
        'workOrderNumber': 'WO-DEMO-${(index + 1).toString().padLeft(4, '0')}',
        'technicianId': 'technician-${index % 150 + 1}',
        'customerId': 'customer-${index % 100 + 1}',
        'arrivedAt': '2026-03-${index % 27 + 1}T09:20:00',
        'completedAt': '2026-03-${index % 27 + 1}T11:10:00',
        'problemDescription': 'Demo issue diagnosis and inspection.',
        'workPerformed': 'Cleaned, tested and documented the demo equipment.',
        'beforePhotos': ['assets/images/categories/appliance.jpg'],
        'afterPhotos': ['assets/images/categories/ac.jpg'],
        'parts': ['Demo filter', 'Demo fastener'],
        'labourInr': 650 + index % 5 * 100,
        'checklist': {
          'Safety isolation': true,
          'Functional test': true,
          'Customer walkthrough': index % 3 != 0,
        },
        'customerConfirmation': index % 3 == 0 ? 'Pending' : 'Confirmed',
        'technicianRemarks': 'Fictional report for UI demonstration.',
        'warranty': '30-day demo workmanship warranty',
        'followUp': 'Schedule next preventive visit.',
        'isDemo': true,
      };
    });
    final invoices = List.generate(200, (index) {
      final config = GstConfig(
        supplierRegistered: index % 5 != 0,
        transactionType: index % 4 == 0 ? 'B2B' : 'B2C',
        placeOfSupply: index % 2 == 0 ? 'Maharashtra' : 'Karnataka',
        supplierStateCode: '27',
        recipientStateCode: index % 2 == 0 ? '27' : '29',
      );
      final tax = GstCalculator.calculate(
        unitPrice: 1499 + index % 20 * 250,
        quantity: 1,
        discount: index % 5 == 0 ? 100 : 0,
        config: config,
      );
      return {
        'id': 'invoice-${index + 1}',
        'invoiceNumber': 'INV-DEMO-${(index + 1).toString().padLeft(5, '0')}',
        'supplierName': marketplace.companies[index % 60]['name'],
        'supplierAddress':
            'Demo Supplier Estate, ${marketplace.companies[index % 60]['city']}',
        'supplierGstin': config.supplierRegistered
            ? 'DEMO-GST-${index + 1}'
            : null,
        'recipientName': index % 4 == 0
            ? marketplace.corporates[index % 30]['name']
            : marketplace.customers[index % 100]['name'],
        'recipientAddress': marketplace.customers[index % 100]['address'],
        'recipientGstin': index % 4 == 0 ? 'DEMO-RECIPIENT-${index + 1}' : null,
        'date': '2026-03-${index % 27 + 1}',
        'placeOfSupply': config.placeOfSupply,
        'stateCode': config.recipientStateCode,
        'sac': '9987${index % 90 + 10}',
        'description': marketplace.services[index % 300]['title'],
        'quantity': 1,
        'unitPrice': tax.taxableValue,
        'discount': index % 5 == 0 ? 100 : 0,
        'taxableValue': tax.taxableValue,
        'cgst': tax.cgst,
        'sgst': tax.sgst,
        'igst': tax.igst,
        'total': tax.grandTotal,
        'status': [
          InvoiceStatus.issued.name,
          InvoiceStatus.paid.name,
          InvoiceStatus.partiallyPaid.name,
          InvoiceStatus.overdue.name,
        ][index % 4],
        'paymentTerms': 'Due within 15 demo days',
        'referenceId': index % 2 == 0
            ? 'contract-${index % 100 + 1}'
            : 'work-order-${index % 300 + 1}',
        'demoNote':
            'SAMPLE / DEMO invoice. No government IRN or payment was issued.',
        'isDemo': true,
      };
    });
    final receipts = List.generate(
      150,
      (index) => {
        'id': 'receipt-${index + 1}',
        'receiptNumber': 'RCPT-DEMO-${(index + 1).toString().padLeft(5, '0')}',
        'invoiceId': 'invoice-${index + 1}',
        'amountInr': 1500 + index % 20 * 300,
        'paidOn': '2026-03-${index % 27 + 1}',
        'method': ['Demo bank transfer', 'Demo UPI', 'Demo card'][index % 3],
        'status': 'Recorded in demo ledger; not a payment confirmation.',
        'isDemo': true,
      },
    );
    final reminders = List.generate(
      100,
      (index) => {
        'id': 'renewal-${index + 1}',
        'contractId': 'contract-${index + 1}',
        'dueOn': '2026-11-${index % 27 + 1}',
        'status': index % 3 == 0 ? 'Sent in demo outbox' : 'Scheduled',
        'isDemo': true,
      },
    );
    final notifications = List.generate(
      200,
      (index) => {
        'id': 'notification-${index + 1}',
        'recipientId': 'customer-${index % 100 + 1}',
        'type': [
          'Contract approval',
          'Technician assigned',
          'Invoice issued',
          'Renewal reminder',
        ][index % 4],
        'referenceId': [
          'contract-${index % 100 + 1}',
          'work-order-${index % 300 + 1}',
          'invoice-${index % 200 + 1}',
        ][index % 3],
        'read': index % 4 == 0,
        'message': 'This is a fictional local demo notification.',
        'isDemo': true,
      },
    );
    final emailOutbox = List.generate(
      100,
      (index) => {
        'id': 'email-${index + 1}',
        'template': [
          'AMC proposal sent',
          'Contract approval requested',
          'Invoice issued',
          'Payment reminder',
          'Receipt issued',
        ][index % 5],
        'to': 'demo-recipient-${index + 1}@demo.sabsudhrega.example',
        'referenceId': 'contract-${index % 100 + 1}',
        'status': [
          'Preview only',
          'Queued in local demo outbox',
          'Simulated delivery',
        ][index % 3],
        'attachment': index % 2 == 0 ? 'sample-document.pdf' : null,
        'isDemo': true,
      },
    );
    final auditEvents = List.generate(
      300,
      (index) => {
        'id': 'audit-${index + 1}',
        'entityType': index % 2 == 0 ? 'contract' : 'workOrder',
        'entityId': index % 2 == 0
            ? 'contract-${index % 100 + 1}'
            : 'work-order-${index % 300 + 1}',
        'action': [
          'Created',
          'Updated',
          'Viewed',
          'Submitted',
          'Approved',
        ][index % 5],
        'actor': marketplace.customers[index % 100]['name'],
        'at': '2026-03-${index % 27 + 1}T12:00:00',
        'isDemo': true,
      },
    );
    final documentVersions = List.generate(
      300,
      (index) => {
        'id': 'document-version-${index + 1}',
        'documentId': index % 2 == 0
            ? 'contract-${index % 100 + 1}'
            : 'work-report-${index % 150 + 1}',
        'version': index % 4 + 1,
        'fileName': index % 2 == 0
            ? 'AMC-DEMO-${index % 100 + 1}.pdf'
            : 'WORK-REPORT-DEMO-${index % 150 + 1}.pdf',
        'createdAt': '2026-03-${index % 27 + 1}',
        'isDemo': true,
      },
    );

    return DemoOperationSnapshot(
      version: version,
      contracts: contracts,
      approvals: approvals,
      workOrders: workOrders,
      workReports: workReports,
      invoices: invoices,
      receipts: receipts,
      renewalReminders: reminders,
      notifications: notifications,
      emailOutbox: emailOutbox,
      auditEvents: auditEvents,
      documentVersions: documentVersions,
    );
  }
}
