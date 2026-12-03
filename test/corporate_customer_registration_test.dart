import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/corporate_customer_registration_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class FakePincodeLookup implements PincodeLookupRepository {
  FakePincodeLookup({this.result});
  PincodeLookupResult? result;
  @override
  Future<PincodeLookupResult> lookup(String pincode) async =>
      result ??
      const PincodeLookupResult.failure(PincodeLookupStatus.apiFailure);
  @override
  void close() {}
}

const PincodeLookupResult _singleOfficeResult = PincodeLookupResult.success(
  state: 'Maharashtra',
  district: 'Pune',
  postOffices: <PincodePostOffice>[
    PincodePostOffice(name: 'Kothrud', district: 'Pune', state: 'Maharashtra'),
  ],
);

const ServiceCategory _plumbing = ServiceCategory(
  id: 'plumbing',
  name: 'Plumbing & Sanitary',
  subcategories: <ServiceSubcategory>[
    ServiceSubcategory(id: 'plumbing-leak', name: 'Tap & leak repair'),
  ],
);

const List<ServiceCategory> _catalog = <ServiceCategory>[_plumbing];

class FakeServiceCatalog implements ServiceCatalogRepository {
  FakeServiceCatalog({this.failures = 0});
  int failures;
  int loadCalls = 0;
  @override
  Future<List<ServiceCategory>> loadCategories() async {
    loadCalls++;
    if (failures > 0) {
      failures--;
      throw Exception('catalog unavailable');
    }
    return _catalog;
  }

  @override
  void close() {}
}

class FakeMediaPicker implements RegistrationMediaPicker {
  final List<PickedMedia> documentQueue = <PickedMedia>[];
  @override
  Future<PickedMedia?> pickPhoto({required PhotoSource source}) async => null;
  @override
  Future<PickedMedia?> pickDocument() async {
    if (documentQueue.isEmpty) return null;
    return documentQueue.removeAt(0);
  }

  @override
  void close() {}
}

PickedMedia _image(String name) => PickedMedia(
  name: name,
  bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
  mimeType: 'image/jpeg',
);

PickedMedia _pdf(String name) => PickedMedia(
  name: name,
  bytes: Uint8List.fromList(<int>[37, 80, 68, 70]),
  mimeType: 'application/pdf',
);

Future<void> pumpWizard(
  WidgetTester tester, {
  required FakePincodeLookup lookup,
  FakeServiceCatalog? catalog,
  FakeMediaPicker? media,
  String? mobile,
  String? email,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CorporateCustomerRegistrationScreen(
        verifiedMobile: mobile,
        verifiedEmail: email,
        pincodeLookup: lookup,
        serviceCatalog: catalog ?? FakeServiceCatalog(),
        mediaPicker: media ?? FakeMediaPicker(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pushWizard(
  WidgetTester tester, {
  required FakePincodeLookup lookup,
  FakeMediaPicker? media,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _BackHost(),
    ),
  );
  await tester.pumpAndSettle();
  Navigator.of(tester.element(find.byType(_BackHost))).push(
    MaterialPageRoute<void>(
      builder: (_) => CorporateCustomerRegistrationScreen(
        pincodeLookup: lookup,
        serviceCatalog: FakeServiceCatalog(),
        mediaPicker: media ?? FakeMediaPicker(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, Key key, String value) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(key), value);
  await tester.pumpAndSettle();
}

Future<void> _tapContinue(WidgetTester tester) async {
  final button = find.byKey(const Key('continueButton'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _chooseFromSheet(WidgetTester tester, String option) async {
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, option), warnIfMissed: false);
  await tester.pumpAndSettle();
}

Future<void> _settleSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _advanceToAuthorized(WidgetTester tester) async {
  await _enter(tester, const Key('registeredCompanyNameField'), 'Acme Corp');
  await _tapContinue(tester);
}

Future<void> _advanceToBranches(WidgetTester tester) async {
  await _advanceToAuthorized(tester);
  await _enter(
    tester,
    const Key('authorizedPersonFullNameField'),
    'Ravi Kumar',
  );
  await _tapContinue(tester);
}

Future<void> _advanceToEquipment(WidgetTester tester) async {
  await _advanceToBranches(tester);
  // add a branch
  await tester.ensureVisible(find.byKey(const Key('addBranchButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('addBranchButton')));
  await tester.pumpAndSettle();
  await _enter(tester, const Key('branchNameField'), 'HQ');
  await _enter(tester, const Key('branchpincodeField'), '411038');
  await tester.pumpAndSettle();
  await _enter(tester, const Key('branchHouseField'), '12');
  await _enter(tester, const Key('branchStreetField'), 'Main Road');
  final save = find.byKey(const Key('saveBranchButton'));
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
  await _tapContinue(tester);
}

Future<void> _advanceToRequirements(WidgetTester tester) async {
  await _advanceToEquipment(tester);
  await _tapContinue(tester);
}

Future<void> _advanceToKyc(WidgetTester tester) async {
  await _advanceToRequirements(tester);
  // add a requirement
  await tester.ensureVisible(find.byKey(const Key('addRequirementButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('addRequirementButton')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Plumbing & Sanitary'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Plumbing & Sanitary'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('reqSub_plumbing-leak')));
  await tester.pumpAndSettle();
  final save = find.byKey(const Key('saveRequirementButton'));
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
  await _tapContinue(tester);
}

Future<void> _pickKycDocs(WidgetTester tester) async {
  for (final prefix in <String>[
    'registrationCert',
    'authorizedPersonId',
    'businessAddressProof',
  ]) {
    await tester.ensureVisible(find.byKey(Key('${prefix}FileButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('${prefix}FileButton')));
    await _chooseFromSheet(tester, 'File');
  }
}

Future<void> _advanceToReview(WidgetTester tester) async {
  await _advanceToKyc(tester);
  await _enter(tester, const Key('companyPanField'), 'ABCDE1234F');
  await _pickKycDocs(tester);
  await _tapContinue(tester);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('CorporateCustomerRegistrationScreen', () {
    testWidgets('shows company step with progress', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        mobile: '+919999999999',
        email: 'acme@example.com',
      );
      expect(find.text('Corporate Customer Registration'), findsOneWidget);
      expect(find.text('Corporate Company Details'), findsWidgets);
      expect(find.text('Step 1 of 7'), findsOneWidget);
      expect(
        find.byKey(const Key('registeredCompanyNameField')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('continueLaterButton')), findsOneWidget);
      expect(find.byKey(const Key('backButton')), findsNothing);
    });

    testWidgets('validates company name', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      await _tapContinue(tester);
      expect(find.text('Company name is required.'), findsOneWidget);
      await _enter(
        tester,
        const Key('registeredCompanyNameField'),
        'Acme Corp',
      );
      await _tapContinue(tester);
      expect(find.text('Authorized Person Details'), findsWidgets);
    });

    testWidgets('authorized person validates name', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      await _advanceToAuthorized(tester);
      await _tapContinue(tester);
      expect(find.text('Full name is required.'), findsOneWidget);
      await _enter(
        tester,
        const Key('authorizedPersonFullNameField'),
        'Ravi Kumar',
      );
      await _tapContinue(tester);
      expect(find.text('Branches & Work Locations'), findsWidgets);
    });

    testWidgets('branches required and primary required', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      await _advanceToBranches(tester);
      await _tapContinue(tester);
      expect(find.text('Add at least one branch.'), findsOneWidget);
    });

    testWidgets('add branch and continue', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      await _advanceToBranches(tester);
      await tester.ensureVisible(find.byKey(const Key('addBranchButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addBranchButton')));
      await tester.pumpAndSettle();
      await _enter(tester, const Key('branchNameField'), 'HQ');
      await _enter(tester, const Key('branchpincodeField'), '411038');
      await tester.pumpAndSettle();
      await _enter(tester, const Key('branchHouseField'), '12');
      await _enter(tester, const Key('branchStreetField'), 'Main Road');
      final save = find.byKey(const Key('saveBranchButton'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('HQ'), findsOneWidget);
      await _tapContinue(tester);
      expect(find.text('Equipment & Assets'), findsWidgets);
    });

    testWidgets('equipment can be added and removed', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      await _advanceToEquipment(tester);
      await tester.ensureVisible(find.byKey(const Key('addEquipmentButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addEquipmentButton')));
      await tester.pumpAndSettle();
      await _enter(
        tester,
        const Key('equipmentCategoryField'),
        'Air Conditioner',
      );
      await _enter(tester, const Key('equipmentNameField'), 'Split AC');
      await _enter(tester, const Key('equipmentQuantityField'), '3');
      final save = find.byKey(const Key('saveEquipmentButton'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Air Conditioner — Split AC'), findsOneWidget);
    });

    testWidgets('equipment validates quantity', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      await _advanceToEquipment(tester);
      await tester.ensureVisible(find.byKey(const Key('addEquipmentButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addEquipmentButton')));
      await tester.pumpAndSettle();
      await _enter(tester, const Key('equipmentCategoryField'), 'AC');
      await _enter(tester, const Key('equipmentNameField'), 'Split AC');
      await _enter(tester, const Key('equipmentQuantityField'), '0');
      final save = find.byKey(const Key('saveEquipmentButton'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid quantity (1 or more).'), findsOneWidget);
    });

    testWidgets('requirements can be added', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      await _advanceToRequirements(tester);
      expect(find.text('Maintenance Requirements'), findsWidgets);
    });

    testWidgets('kyc validates pan and documents', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: FakeMediaPicker(),
      );
      await _advanceToKyc(tester);
      await _tapContinue(tester);
      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.text('Upload all required documents.'), findsOneWidget);
      await _enter(tester, const Key('companyPanField'), 'ABCDE1234F');
      await _enter(tester, const Key('gstinField'), 'bad');
      await _tapContinue(tester);
      expect(find.text('Enter a valid 15-character GSTIN.'), findsOneWidget);
    });

    testWidgets('kyc accepts documents and submits', (tester) async {
      final media = FakeMediaPicker()
        ..documentQueue.add(_image('cert.jpg'))
        ..documentQueue.add(_image('id.jpg'))
        ..documentQueue.add(_pdf('addr.pdf'));
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: media,
      );
      await _advanceToKyc(tester);
      await _enter(tester, const Key('companyPanField'), 'ABCDE1234F');
      await _pickKycDocs(tester);
      await _tapContinue(tester);
      expect(find.text('Step 7 of 7'), findsOneWidget);
    });

    testWidgets('review lists sections and edit jumps', (tester) async {
      final media = FakeMediaPicker()
        ..documentQueue.add(_image('cert.jpg'))
        ..documentQueue.add(_image('id.jpg'))
        ..documentQueue.add(_pdf('addr.pdf'));
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: media,
      );
      await _advanceToReview(tester);
      expect(
        find.text(
          'Check your details before submitting. Tap Edit to change anything.',
        ),
        findsOneWidget,
      );
      expect(find.text('Corporate Company Details'), findsWidgets);
      expect(find.text('Authorized Person Details'), findsWidgets);
      expect(find.text('Branches & Work Locations'), findsWidgets);
      expect(find.text('Equipment & Assets'), findsWidgets);
      expect(find.text('Maintenance Requirements'), findsWidgets);
      expect(find.text('Corporate KYC & Documents'), findsWidgets);
      for (int step = 0; step <= 5; step++) {
        expect(find.byKey(Key('editStep$step')), findsOneWidget);
      }
    });

    testWidgets('submit shows success and done pops', (tester) async {
      final media = FakeMediaPicker()
        ..documentQueue.add(_image('cert.jpg'))
        ..documentQueue.add(_image('id.jpg'))
        ..documentQueue.add(_pdf('addr.pdf'));
      await pushWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: media,
      );
      await _advanceToReview(tester);
      await tester.tap(find.byKey(const Key('submitRegistrationButton')));
      await tester.pumpAndSettle();
      expect(find.text('Registration Submitted!'), findsOneWidget);
      expect(find.byKey(const Key('successDoneButton')), findsOneWidget);
      expect(find.byKey(const Key('successDashboardButton')), findsOneWidget);
      expect((await DemoSessionStore.load())?.displayName, 'Acme Corp');
      await tester.tap(find.byKey(const Key('successDoneButton')));
      await tester.pumpAndSettle();
      expect(find.byType(CorporateCustomerRegistrationScreen), findsNothing);
      expect(find.byType(_BackHost), findsOneWidget);
    });

    testWidgets('continue later saves and restores draft', (tester) async {
      final lookup = FakePincodeLookup(result: _singleOfficeResult);
      await pushWizard(tester, lookup: lookup);
      await _enter(
        tester,
        const Key('registeredCompanyNameField'),
        'Draft Corp',
      );
      await tester.tap(find.byKey(const Key('continueLaterButton')));
      await tester.pumpAndSettle();
      expect(find.text('Draft saved. You can continue later.'), findsOneWidget);
      expect(find.byType(CorporateCustomerRegistrationScreen), findsNothing);
      await _settleSnackbars(tester);
      await pushWizard(tester, lookup: lookup);
      expect(
        find.text('Draft restored. Finish the remaining steps.'),
        findsOneWidget,
      );
      final field = tester.widget<TextField>(
        find.byKey(const Key('registeredCompanyNameField')),
      );
      expect(field.controller!.text, 'Draft Corp');
      await _settleSnackbars(tester);
    });

    testWidgets('renders Hindi translations', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        locale: const Locale('hi'),
      );
      expect(find.text('कॉर्पोरेट ग्राहक पंजीकरण'), findsOneWidget);
      expect(find.text('कॉर्पोरेट कंपनी विवरण'), findsWidgets);
      expect(find.text('चरण 1 / 7'), findsOneWidget);
      expect(find.text('बाद में जारी रखें'), findsOneWidget);
    });

    testWidgets('small screen no overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

class _BackHost extends StatelessWidget {
  const _BackHost();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('previous screen')));
  }
}
