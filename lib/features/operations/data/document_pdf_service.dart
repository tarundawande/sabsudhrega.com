import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DocumentPdfService {
  const DocumentPdfService._();

  static Future<Uint8List> customerSummary(
    String title,
    Map<String, String> fields,
    String localeCode,
  ) async {
    final theme = await _theme();
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageTheme: theme,
        build: (_) => [
          _header(title),
          _sampleBanner(localeCode),
          _keyValueTable([
            for (final e in fields.entries) [e.key, e.value],
          ]),
        ],
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> contract(
    Map<String, dynamic> data, {
    String localeCode = 'en',
  }) async {
    final theme = await _theme();
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: theme,
        header: (_) => _header(_t(localeCode, 'ANNUAL MAINTENANCE CONTRACT')),
        footer: (context) => _footer(context, localeCode),
        build: (_) => [
          _sampleBanner(localeCode),
          _keyValueTable([
            [_t(localeCode, 'Contract number'), '${data['contractNumber']}'],
            [_t(localeCode, 'Proposal number'), '${data['proposalNumber']}'],
            [_t(localeCode, 'Contract type'), '${data['type']}'],
            [_t(localeCode, 'Status'), '${data['status']}'],
            [
              _t(localeCode, 'Effective period'),
              '${data['startDate']} to ${data['endDate']}',
            ],
          ]),
          pw.SizedBox(height: 16),
          _section(_t(localeCode, 'Parties'), [
            'Service provider: ${data['providerName']}\n${data['providerAddress']}\nGSTIN: ${data['gstin']}',
            'Client: ${data['clientName']}\n${data['clientAddress']}\nContact: ${data['contactPerson']}',
          ]),
          _section(_t(localeCode, 'Scope of work'), [
            '${data['description']}',
            'Included: ${(data['includedServices'] as List<dynamic>).join(', ')}',
            'Excluded: ${(data['excludedServices'] as List<dynamic>).join(', ')}',
            'Frequency: ${data['frequency']} | Included visits: ${data['includedVisits']}',
          ]),
          _section(_t(localeCode, 'Service levels and coverage'), [
            'Response SLA: ${data['responseSlaHours']} hours',
            'Resolution SLA: ${data['resolutionSlaHours']} hours',
            'Emergency support: ${data['emergencySupport']}',
            'Spare parts: ${data['sparePartsCoverage']} | Labour: ${data['labourCoverage']}',
          ]),
          pw.NewPage(),
          _section(_t(localeCode, 'Covered locations'), [
            (data['branches'] as List<dynamic>).join('\n'),
          ]),
          _equipmentTable(data['equipment'] as List<dynamic>, localeCode),
          _section(_t(localeCode, 'Commercial terms'), [
            'Base price: INR ${data['baseAmountInr']}',
            'Applicable tax rate: ${data['taxRate']}% (demo calculation only)',
            'Milestones: ${(data['paymentMilestones'] as List<dynamic>).join('; ')}',
            'Renewal: ${data['renewalTerms']}',
            'Cancellation: ${data['cancellationTerms']}',
          ]),
          _section(_t(localeCode, 'Acceptance and signature preparation'), [
            'Provider authorized representative: ______________________________',
            'Client authorized representative: ________________________________',
            'Date: ____________________',
            'This area is prepared for future e-sign integration. It is not a digital signature.',
          ]),
          _section(_t(localeCode, 'Annexures'), [
            (data['attachments'] as List<dynamic>).join('\n'),
          ]),
        ],
      ),
    );
    return document.save();
  }

  static Future<Uint8List> invoice(
    Map<String, dynamic> data, {
    String localeCode = 'en',
  }) async {
    final theme = await _theme();
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: theme,
        header: (_) => _header(_t(localeCode, 'TAX INVOICE')),
        footer: (context) => _footer(context, localeCode),
        build: (_) => [
          _sampleBanner(localeCode),
          _keyValueTable([
            [_t(localeCode, 'Invoice number'), '${data['invoiceNumber']}'],
            [_t(localeCode, 'Invoice date'), '${data['date']}'],
            [_t(localeCode, 'Reference'), '${data['referenceId']}'],
            [
              _t(localeCode, 'Place of supply'),
              '${data['placeOfSupply']} (${data['stateCode']})',
            ],
            [_t(localeCode, 'Status'), '${data['status']}'],
          ]),
          pw.SizedBox(height: 16),
          _section(_t(localeCode, 'Supplier'), [
            '${data['supplierName']}\n${data['supplierAddress']}\nGSTIN: ${data['supplierGstin'] ?? 'Not registered'}',
          ]),
          _section(_t(localeCode, 'Recipient'), [
            '${data['recipientName']}\n${data['recipientAddress']}\nGSTIN: ${data['recipientGstin'] ?? 'Not provided'}',
          ]),
          pw.TableHelper.fromTextArray(
            headers: [
              _t(localeCode, 'Description'),
              _t(localeCode, 'SAC'),
              _t(localeCode, 'Qty'),
              _t(localeCode, 'Taxable value'),
              _t(localeCode, 'Total'),
            ],
            data: [
              [
                '${data['description']}',
                '${data['sac']}',
                '${data['quantity']}',
                'INR ${data['taxableValue']}',
                'INR ${data['total']}',
              ],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xff2563eb),
            ),
            cellPadding: const pw.EdgeInsets.all(6),
          ),
          pw.SizedBox(height: 14),
          _keyValueTable([
            [_t(localeCode, 'Discount'), 'INR ${data['discount']}'],
            ['CGST', 'INR ${data['cgst']}'],
            ['SGST', 'INR ${data['sgst']}'],
            ['IGST', 'INR ${data['igst']}'],
            [_t(localeCode, 'Invoice total'), 'INR ${data['total']}'],
          ]),
          _section(_t(localeCode, 'Payment terms'), [
            _t(localeCode, '${data['paymentTerms']}'),
            _t(localeCode, '${data['demoNote']}'),
          ]),
        ],
      ),
    );
    return document.save();
  }

  static Future<Uint8List> workReport(
    Map<String, dynamic> data, {
    String localeCode = 'en',
  }) async {
    final theme = await _theme();
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: theme,
        header: (_) =>
            _header(_t(localeCode, 'SERVICE WORK COMPLETION REPORT')),
        footer: (context) => _footer(context, localeCode),
        build: (_) => [
          _sampleBanner(localeCode),
          _keyValueTable([
            [_t(localeCode, 'Work order'), '${data['workOrderNumber']}'],
            [_t(localeCode, 'Service request'), '${data['workOrderId']}'],
            [_t(localeCode, 'Technician'), '${data['technicianId']}'],
            [_t(localeCode, 'Customer'), '${data['customerId']}'],
            [
              _t(localeCode, 'Arrival / completion'),
              '${data['arrivedAt']} / ${data['completedAt']}',
            ],
          ]),
          _section(_t(localeCode, 'Problem and work performed'), [
            '${data['problemDescription']}',
            '${data['workPerformed']}',
          ]),
          _section(_t(localeCode, 'Parts and labour'), [
            'Parts: ${(data['parts'] as List<dynamic>).join(', ')}',
            'Labour: INR ${data['labourInr']}',
          ]),
          _section(_t(localeCode, 'Checklist'), [
            (data['checklist'] as Map<dynamic, dynamic>).entries
                .map((entry) => '${entry.key}: ${entry.value}')
                .join('\n'),
          ]),
          _section(_t(localeCode, 'Customer confirmation'), [
            '${_t(localeCode, 'Status')}: ${_t(localeCode, '${data['customerConfirmation']}')}',
            _t(
              localeCode,
              'A technician submission is not treated as customer approval.',
            ),
          ]),
          _section(_t(localeCode, 'Photos'), [
            'Before: ${(data['beforePhotos'] as List<dynamic>).join(', ')}',
            'After: ${(data['afterPhotos'] as List<dynamic>).join(', ')}',
          ]),
          _section(_t(localeCode, 'Remarks and follow-up'), [
            '${data['technicianRemarks']}',
            'Warranty: ${data['warranty']}',
            'Follow-up: ${data['followUp']}',
          ]),
        ],
      ),
    );
    return document.save();
  }

  static Future<Uint8List> receipt(
    Map<String, dynamic> data, {
    String localeCode = 'en',
  }) async {
    final theme = await _theme();
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: theme,
        header: (_) => _header(_t(localeCode, 'PAYMENT RECEIPT')),
        footer: (context) => _footer(context, localeCode),
        build: (_) => [
          _sampleBanner(localeCode),
          _keyValueTable([
            [_t(localeCode, 'Receipt number'), '${data['receiptNumber']}'],
            [_t(localeCode, 'Invoice'), '${data['invoiceId']}'],
            [_t(localeCode, 'Amount'), 'INR ${data['amountInr']}'],
            [_t(localeCode, 'Paid on'), '${data['paidOn']}'],
            [_t(localeCode, 'Method'), '${data['method']}'],
          ]),
          _section(_t(localeCode, 'Payment status'), [
            _t(localeCode, '${data['status']}'),
            _t(
              localeCode,
              'This receipt is a fictional demo record and not proof of a real payment.',
            ),
          ]),
        ],
      ),
    );
    return document.save();
  }

  static Future<Uint8List> documentVersion(
    Map<String, dynamic> data, {
    String localeCode = 'en',
  }) async {
    final theme = await _theme();
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: theme,
        header: (_) => _header(_t(localeCode, 'DOCUMENT VERSION RECORD')),
        footer: (context) => _footer(context, localeCode),
        build: (_) => [
          _sampleBanner(localeCode),
          _keyValueTable([
            [_t(localeCode, 'Document ID'), '${data['documentId']}'],
            [_t(localeCode, 'File name'), '${data['fileName']}'],
            [_t(localeCode, 'Version'), '${data['version']}'],
            [_t(localeCode, 'Created at'), '${data['createdAt']}'],
          ]),
          _section(_t(localeCode, 'Demo limitation'), [
            'This is a local demo document-version record.',
            'It is not an uploaded, signed, or legally controlled document.',
          ]),
        ],
      ),
    );
    return document.save();
  }

  static Future<pw.PageTheme> _theme() async {
    WidgetsFlutterBinding.ensureInitialized();
    final font = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansDevanagari.ttf'),
    );
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );
  }

  static pw.Widget _header(String title) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'SABSUDHREGA',
        style: pw.TextStyle(
          fontSize: 20,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.blue800,
        ),
      ),
      pw.Text(
        title,
        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
      ),
      pw.Divider(color: PdfColors.blue800),
    ],
  );

  static pw.Widget _footer(pw.Context context, String localeCode) => pw.Align(
    alignment: pw.Alignment.centerRight,
    child: pw.Text(
      '${_t(localeCode, 'SAMPLE / DEMO')}  |  ${_t(localeCode, 'Page')} ${context.pageNumber} ${_t(localeCode, 'of')} ${context.pagesCount}',
    ),
  );

  static pw.Widget _sampleBanner(String localeCode) => pw.Container(
    padding: const pw.EdgeInsets.all(8),
    color: PdfColors.amber100,
    child: pw.Text(
      _t(localeCode, 'SAMPLE / DEMO DOCUMENT - NOT LEGALLY BINDING'),
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
    ),
  );

  static pw.Widget _section(String title, List<String> lines) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue800,
          ),
        ),
        pw.SizedBox(height: 5),
        ...lines.map(
          (line) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Text(line),
          ),
        ),
      ],
    ),
  );

  static pw.Widget _keyValueTable(List<List<String>> rows) =>
      pw.TableHelper.fromTextArray(
        data: rows,
        columnWidths: {
          0: const pw.FlexColumnWidth(1),
          1: const pw.FlexColumnWidth(2),
        },
        cellPadding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        border: pw.TableBorder.all(color: PdfColors.grey300),
      );

  static pw.Widget _equipmentTable(
    List<dynamic> equipment,
    String localeCode,
  ) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14),
    child: pw.TableHelper.fromTextArray(
      headers: [_t(localeCode, 'Equipment'), _t(localeCode, 'Serial number')],
      data: equipment
          .map((item) => ['${item['name']}', '${item['serial']}'])
          .toList(),
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColor.fromInt(0xff2563eb),
      ),
    ),
  );

  static String _t(String localeCode, String text) {
    if (localeCode != 'hi') return text;
    const translations = <String, String>{
      'ANNUAL MAINTENANCE CONTRACT': 'वार्षिक रखरखाव अनुबंध',
      'TAX INVOICE': 'कर चालान',
      'SERVICE WORK COMPLETION REPORT': 'सेवा कार्य पूर्णता रिपोर्ट',
      'PAYMENT RECEIPT': 'भुगतान रसीद',
      'DOCUMENT VERSION RECORD': 'दस्तावेज़ संस्करण रिकॉर्ड',
      'SAMPLE / DEMO DOCUMENT - NOT LEGALLY BINDING':
          'नमूना / डेमो दस्तावेज़ - कानूनी रूप से बाध्यकारी नहीं',
      'SAMPLE / DEMO': 'नमूना / डेमो',
      'Page': 'पृष्ठ',
      'of': 'में से',
      'Contract number': 'अनुबंध संख्या',
      'Proposal number': 'प्रस्ताव संख्या',
      'Contract type': 'अनुबंध प्रकार',
      'Status': 'स्थिति',
      'Effective period': 'प्रभावी अवधि',
      'Parties': 'पक्ष',
      'Scope of work': 'कार्य का दायरा',
      'Service levels and coverage': 'सेवा स्तर और कवरेज',
      'Covered locations': 'कवर किए गए स्थान',
      'Commercial terms': 'वाणिज्यिक शर्तें',
      'Acceptance and signature preparation': 'स्वीकृति और हस्ताक्षर तैयारी',
      'Annexures': 'संलग्नक',
      'Invoice number': 'चालान संख्या',
      'Invoice date': 'चालान दिनांक',
      'Reference': 'संदर्भ',
      'Place of supply': 'आपूर्ति का स्थान',
      'Supplier': 'आपूर्तिकर्ता',
      'Recipient': 'प्राप्तकर्ता',
      'Description': 'विवरण',
      'SAC': 'एसएसी',
      'Qty': 'मात्रा',
      'Taxable value': 'कर योग्य मूल्य',
      'Total': 'कुल',
      'Discount': 'छूट',
      'Invoice total': 'चालान कुल',
      'Payment terms': 'भुगतान शर्तें',
      'Work order': 'कार्य आदेश',
      'Service request': 'सेवा अनुरोध',
      'Technician': 'तकनीशियन',
      'Customer': 'ग्राहक',
      'Arrival / completion': 'आगमन / पूर्णता',
      'Problem and work performed': 'समस्या और किया गया कार्य',
      'Parts and labour': 'पुर्जे और श्रम',
      'Checklist': 'जाँच सूची',
      'Customer confirmation': 'ग्राहक पुष्टि',
      'Photos': 'फ़ोटो',
      'Remarks and follow-up': 'टिप्पणियाँ और अनुवर्ती कार्य',
      'Receipt number': 'रसीद संख्या',
      'Invoice': 'चालान',
      'Amount': 'राशि',
      'Paid on': 'भुगतान दिनांक',
      'Method': 'तरीका',
      'Payment status': 'भुगतान स्थिति',
      'Document ID': 'दस्तावेज़ आईडी',
      'File name': 'फ़ाइल नाम',
      'Version': 'संस्करण',
      'Created at': 'निर्मित दिनांक',
      'Demo limitation': 'डेमो सीमा',
      'Equipment': 'उपकरण',
      'Serial number': 'क्रमांक',
      'issued': 'जारी',
      'Pending': 'लंबित',
      'Fictional demo record. External processing has not occurred.':
          'काल्पनिक डेमो रिकॉर्ड। कोई बाहरी प्रक्रिया नहीं हुई है।',
      'Recorded in demo ledger; not a payment confirmation.':
          'डेमो लेजर में दर्ज; भुगतान की पुष्टि नहीं।',
      'This receipt is a fictional demo record and not proof of a real payment.': 'यह रसीद काल्पनिक डेमो रिकॉर्ड है और वास्तविक भुगतान का प्रमाण नहीं है।',
      'A technician submission is not treated as customer approval.':
          'तकनीशियन द्वारा जमा रिपोर्ट को ग्राहक की स्वीकृति नहीं माना जाता।',
      'SAMPLE / DEMO invoice. No government IRN or payment was issued.':
          'नमूना / डेमो चालान। कोई सरकारी आईआरएन या भुगतान जारी नहीं हुआ।',
      'Due within 15 demo days': 'डेमो के 15 दिनों के भीतर देय',
    };
    return translations[text] ?? text;
  }
}
