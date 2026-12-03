import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_technician_registration_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class FakePincodeLookup implements PincodeLookupRepository {
  FakePincodeLookup({this.result});

  PincodeLookupResult? result;

  int calls = 0;
  final List<String> requested = <String>[];

  @override
  Future<PincodeLookupResult> lookup(String pincode) async {
    calls++;
    requested.add(pincode);
    return result ??
        const PincodeLookupResult.failure(PincodeLookupStatus.apiFailure);
  }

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

const PincodeLookupResult _multiOfficeResult = PincodeLookupResult.success(
  state: 'Maharashtra',
  district: 'Pune',
  postOffices: <PincodePostOffice>[
    PincodePostOffice(name: 'Kothrud', district: 'Pune', state: 'Maharashtra'),
    PincodePostOffice(
      name: 'Karve Nagar',
      district: 'Pune',
      state: 'Maharashtra',
    ),
  ],
);

const ServiceCategory _plumbing = ServiceCategory(
  id: 'plumbing',
  name: 'Plumbing & Sanitary',
  subcategories: <ServiceSubcategory>[
    ServiceSubcategory(id: 'plumbing-leak', name: 'Tap & leak repair'),
    ServiceSubcategory(id: 'plumbing-drain', name: 'Blocked drain cleaning'),
  ],
);

const ServiceCategory _electrical = ServiceCategory(
  id: 'electrical',
  name: 'Electrical & Wiring',
  subcategories: <ServiceSubcategory>[
    ServiceSubcategory(id: 'electrical-fan', name: 'Fan repair'),
  ],
);

const List<ServiceCategory> _catalog = <ServiceCategory>[
  _plumbing,
  _electrical,
];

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
  final List<PickedMedia> photoQueue = <PickedMedia>[];
  final List<PickedMedia> documentQueue = <PickedMedia>[];

  int photoCalls = 0;
  int documentCalls = 0;
  final List<PhotoSource> photoSources = <PhotoSource>[];

  @override
  Future<PickedMedia?> pickPhoto({required PhotoSource source}) async {
    photoCalls++;
    photoSources.add(source);
    if (photoQueue.isEmpty) {
      return null;
    }
    return photoQueue.removeAt(0);
  }

  @override
  Future<PickedMedia?> pickDocument() async {
    documentCalls++;
    if (documentQueue.isEmpty) {
      return null;
    }
    return documentQueue.removeAt(0);
  }

  @override
  void close() {}
}

PickedMedia _image(String name) {
  return PickedMedia(
    name: name,
    bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
    mimeType: 'image/jpeg',
  );
}

PickedMedia _pdf(String name) {
  return PickedMedia(
    name: name,
    bytes: Uint8List.fromList(<int>[37, 80, 68, 70]),
    mimeType: 'application/pdf',
  );
}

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
      home: IndividualTechnicianRegistrationScreen(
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
  FakeServiceCatalog? catalog,
  FakeMediaPicker? media,
  String? mobile,
  String? email,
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
      builder: (_) => IndividualTechnicianRegistrationScreen(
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

/// Drains auto-dismissing snackbars so no timers are pending at test end.
Future<void> _settleSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _advanceToServices(WidgetTester tester) async {
  await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
  await _tapContinue(tester);
}

Future<void> _advanceToWorkLocation(WidgetTester tester) async {
  await _advanceToServices(tester);
  await tester.ensureVisible(find.text('Plumbing & Sanitary'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Plumbing & Sanitary'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('subcategory_plumbing-leak')));
  await tester.pumpAndSettle();
  await _tapContinue(tester);
}

Future<void> _fillWorkLocation(WidgetTester tester) async {
  await _enter(tester, const Key('pincodeField'), '411038');
  await tester.pumpAndSettle();
  await _enter(tester, const Key('houseField'), '12');
  await _enter(tester, const Key('streetField'), 'Main Road');
}

Future<void> _addWorkCoverage(WidgetTester tester) async {
  final button = find.byKey(const Key('addWorkCoverageButton'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _advanceToKyc(WidgetTester tester) async {
  await _advanceToWorkLocation(tester);
  await _fillWorkLocation(tester);
  await _addWorkCoverage(tester);
  await _tapContinue(tester);
}

Future<void> _pickKycDocuments(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('identityProofFileButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('identityProofFileButton')));
  await _chooseFromSheet(tester, 'File');

  await tester.ensureVisible(find.byKey(const Key('addressProofFileButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('addressProofFileButton')));
  await _chooseFromSheet(tester, 'File');
}

Future<void> _advanceToPhoto(WidgetTester tester) async {
  await _advanceToKyc(tester);
  await _enter(tester, const Key('aadhaarField'), '123456789012');
  await _pickKycDocuments(tester);
  await _tapContinue(tester);
}

Future<void> _advanceToReview(WidgetTester tester) async {
  await _advanceToPhoto(tester);
  await tester.ensureVisible(find.byKey(const Key('takePhotoButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('takePhotoButton')));
  await _chooseFromSheet(tester, 'Camera');
  await _tapContinue(tester);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('IndividualTechnicianRegistrationScreen', () {
    testWidgets('shows personal details step with progress and contacts', (
      tester,
    ) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        mobile: '+919999999999',
        email: 'ravi@example.com',
      );

      expect(find.text('Individual Technician Registration'), findsOneWidget);
      expect(find.text('Personal Details'), findsWidgets);
      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(find.byKey(const Key('fullNameField')), findsOneWidget);
      expect(find.text('+919999999999'), findsOneWidget);
      expect(find.text('ravi@example.com'), findsOneWidget);
      expect(find.byKey(const Key('continueLaterButton')), findsOneWidget);
      expect(find.byKey(const Key('continueButton')), findsOneWidget);
      expect(find.byKey(const Key('backButton')), findsNothing);
      expect(find.text('No photo added'), findsOneWidget);
    });

    testWidgets('validates full name before advancing', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _tapContinue(tester);
      expect(find.text('Full name is required.'), findsOneWidget);
      expect(find.text('Step 1 of 6'), findsOneWidget);

      await _enter(tester, const Key('fullNameField'), 'A');
      await _tapContinue(tester);
      expect(
        find.text('Enter your full name (at least 2 characters).'),
        findsOneWidget,
      );

      await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
      await _tapContinue(tester);
      expect(find.text('Select Services'), findsWidgets);
      expect(find.text('Step 2 of 6'), findsOneWidget);
    });

    testWidgets('back button returns to previous step keeping entered data', (
      tester,
    ) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _advanceToServices(tester);
      expect(find.text('Step 2 of 6'), findsOneWidget);

      await tester.tap(find.byKey(const Key('backButton')));
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 6'), findsOneWidget);
      final nameField = tester.widget<TextField>(
        find.byKey(const Key('fullNameField')),
      );
      expect(nameField.controller!.text, 'Ravi Kumar');
    });

    testWidgets('catalogue loads, search filters and shows empty state', (
      tester,
    ) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        catalog: FakeServiceCatalog(),
      );

      await _advanceToServices(tester);
      expect(find.text('Plumbing & Sanitary'), findsOneWidget);
      expect(find.text('Electrical & Wiring'), findsOneWidget);

      await _enter(tester, const Key('serviceSearchField'), 'zzz');
      expect(find.text('No services match your search.'), findsOneWidget);
      expect(find.text('Plumbing & Sanitary'), findsNothing);

      await tester.tap(find.byKey(const Key('clearServiceSearchButton')));
      await tester.pumpAndSettle();
      expect(find.text('Plumbing & Sanitary'), findsOneWidget);

      await _enter(tester, const Key('serviceSearchField'), 'electric');
      expect(find.text('Electrical & Wiring'), findsOneWidget);
      expect(find.text('Plumbing & Sanitary'), findsNothing);
    });

    testWidgets('catalogue failure shows error and retry recovers', (
      tester,
    ) async {
      final catalog = FakeServiceCatalog(failures: 1);
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        catalog: catalog,
      );

      await _advanceToServices(tester);
      expect(
        find.text('Could not load services. Please try again.'),
        findsOneWidget,
      );
      expect(catalog.loadCalls, 1);

      await tester.ensureVisible(find.text('Retry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(catalog.loadCalls, 2);
      expect(find.text('Plumbing & Sanitary'), findsOneWidget);
      expect(
        find.text('Could not load services. Please try again.'),
        findsNothing,
      );
    });

    testWidgets('requires a category and a sub-service selection', (
      tester,
    ) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _advanceToServices(tester);
      await _tapContinue(tester);
      expect(
        find.text('Select at least one service and one sub-service.'),
        findsOneWidget,
      );
      expect(find.text('Step 2 of 6'), findsOneWidget);

      await tester.ensureVisible(find.text('Plumbing & Sanitary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plumbing & Sanitary'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('subcategory_plumbing-leak')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('selectedSubcategory_plumbing-leak')),
        findsOneWidget,
      );

      await _tapContinue(tester);
      expect(find.text('Work Location'), findsWidgets);
      expect(find.text('Step 3 of 6'), findsOneWidget);
    });

    testWidgets(
      'work location requires address and coverage; duplicate coverage is rejected',
      (tester) async {
        final lookup = FakePincodeLookup(result: _singleOfficeResult);
        await pumpWizard(tester, lookup: lookup);

        await _advanceToWorkLocation(tester);
        await _fillWorkLocation(tester);
        await _tapContinue(tester);
        expect(find.text('Add at least one coverage area.'), findsOneWidget);
        expect(find.text('Step 3 of 6'), findsOneWidget);

        await _addWorkCoverage(tester);
        expect(find.text('Kothrud, Pune, Maharashtra, 411038'), findsOneWidget);
        expect(find.text('Add at least one coverage area.'), findsNothing);

        await _addWorkCoverage(tester);
        expect(
          find.text('This coverage area is already added.'),
          findsOneWidget,
        );
        expect(find.text('Kothrud, Pune, Maharashtra, 411038'), findsOneWidget);
        await _settleSnackbars(tester);

        await _tapContinue(tester);
        expect(find.text('KYC Verification'), findsWidgets);
        expect(find.text('Step 4 of 6'), findsOneWidget);
        expect(lookup.calls, 1);
      },
    );

    testWidgets('requires post office selection when lookup returns several', (
      tester,
    ) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _multiOfficeResult),
      );

      await _advanceToWorkLocation(tester);
      await _fillWorkLocation(tester);
      await _tapContinue(tester);
      expect(find.text('Select your Post Office / Area.'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('postOfficeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('postOfficeDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('postOfficeOption_1')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      final dropdown = tester.widget<DropdownButtonFormField<int>>(
        find.byKey(const Key('postOfficeDropdown')),
      );
      expect(dropdown.initialValue, 1);

      await _addWorkCoverage(tester);
      await _tapContinue(tester);
      expect(find.text('KYC Verification'), findsWidgets);
      expect(find.text('Select your Post Office / Area.'), findsNothing);
    });

    testWidgets('kyc validates fields and accepts picked documents', (
      tester,
    ) async {
      final media = FakeMediaPicker()
        ..documentQueue.add(_image('aadhaar-front.jpg'))
        ..documentQueue.add(_pdf('address-proof.pdf'));
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: media,
      );

      await _advanceToKyc(tester);

      final legalName = tester.widget<TextField>(
        find.byKey(const Key('kycLegalNameField')),
      );
      expect(legalName.controller!.text, 'Ravi Kumar');
      expect(find.text('KYC Status'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);

      await _tapContinue(tester);
      expect(
        find.text('Enter a valid 12-digit Aadhaar number.'),
        findsOneWidget,
      );
      expect(find.text('Identity proof document is required.'), findsOneWidget);
      expect(find.text('Address proof document is required.'), findsOneWidget);

      await _enter(tester, const Key('aadhaarField'), '123456789012');
      await _enter(tester, const Key('panField'), 'bad-pan');
      await _tapContinue(tester);
      expect(find.text('Enter a valid PAN (e.g. ABCDE1234F).'), findsOneWidget);
      expect(find.text('Enter a valid 12-digit Aadhaar number.'), findsNothing);

      await _enter(tester, const Key('panField'), '');
      await _pickKycDocuments(tester);
      expect(find.text('aadhaar-front.jpg'), findsOneWidget);
      expect(find.text('address-proof.pdf'), findsOneWidget);
      expect(media.documentCalls, 2);

      await _tapContinue(tester);
      expect(find.text('Step 5 of 6'), findsOneWidget);
      expect(find.byKey(const Key('takePhotoButton')), findsOneWidget);
    });

    testWidgets('profile photo is required and can be picked from camera', (
      tester,
    ) async {
      final media = FakeMediaPicker()
        ..photoQueue.add(_image('selfie.jpg'))
        ..documentQueue.add(_image('aadhaar-front.jpg'))
        ..documentQueue.add(_pdf('address-proof.pdf'));
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: media,
      );

      await _advanceToPhoto(tester);

      await _tapContinue(tester);
      expect(find.text('Profile photo is required.'), findsOneWidget);
      expect(find.text('Step 5 of 6'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('takePhotoButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('takePhotoButton')));
      await _chooseFromSheet(tester, 'Camera');

      expect(media.photoCalls, 1);
      expect(media.photoSources, <PhotoSource>[PhotoSource.camera]);
      expect(find.byKey(const Key('changePhotoButton')), findsOneWidget);
      expect(find.byKey(const Key('removePhotoButton')), findsOneWidget);
      expect(find.text('Profile photo is required.'), findsNothing);

      await _tapContinue(tester);
      expect(find.text('Step 6 of 6'), findsOneWidget);
      expect(find.byKey(const Key('submitRegistrationButton')), findsOneWidget);
    });

    testWidgets('review lists every section and edit jumps to a step', (
      tester,
    ) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: (FakeMediaPicker()
          ..photoQueue.add(_image('selfie.jpg'))
          ..documentQueue.add(_image('aadhaar-front.jpg'))
          ..documentQueue.add(_pdf('address-proof.pdf'))),
      );

      await _advanceToReview(tester);

      expect(
        find.text(
          'Check your details before submitting. Tap Edit to change anything.',
        ),
        findsOneWidget,
      );
      expect(find.text('Personal Details'), findsWidgets);
      expect(find.text('Selected Services'), findsOneWidget);
      expect(find.text('Address & Coverage'), findsOneWidget);
      expect(find.text('KYC Details'), findsOneWidget);
      expect(find.text('Profile Photo'), findsWidgets);
      expect(find.text('Ravi Kumar'), findsWidgets);
      expect(find.text('Tap & leak repair'), findsOneWidget);
      expect(
        find.text('12, Main Road, Kothrud, Pune, Maharashtra, 411038'),
        findsOneWidget,
      );
      expect(find.text('Kothrud, Pune, Maharashtra, 411038'), findsOneWidget);
      expect(find.text('••••••••9012'), findsOneWidget);
      expect(find.text('aadhaar-front.jpg'), findsOneWidget);
      expect(find.text('address-proof.pdf'), findsOneWidget);
      expect(find.text('selfie.jpg'), findsWidgets);
      expect(find.text('Pending'), findsOneWidget);
      for (int step = 0; step <= 4; step++) {
        expect(find.byKey(Key('editStep$step')), findsOneWidget);
      }

      await tester.ensureVisible(find.byKey(const Key('editStep2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('editStep2')));
      await tester.pumpAndSettle();

      expect(find.text('Work Location'), findsWidgets);
      final pinField = tester.widget<TextField>(
        find.byKey(const Key('pincodeField')),
      );
      expect(pinField.controller!.text, '411038');
      final stateField = tester.widget<TextField>(
        find.byKey(const Key('stateField')),
      );
      expect(stateField.controller!.text, 'Maharashtra');
    });

    testWidgets('submitting shows the success screen and done pops', (
      tester,
    ) async {
      final media = FakeMediaPicker()
        ..photoQueue.add(_image('selfie.jpg'))
        ..documentQueue.add(_image('aadhaar-front.jpg'))
        ..documentQueue.add(_pdf('address-proof.pdf'));
      await pushWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        media: media,
      );

      await _advanceToReview(tester);
      await tester.tap(find.byKey(const Key('submitRegistrationButton')));
      await tester.pumpAndSettle();

      expect(find.text('Registration Submitted!'), findsOneWidget);
      final account = await DemoSessionStore.load();
      expect(account?.accountType.name, 'individualTechnician');
      expect(account?.displayName, 'Ravi Kumar');
      expect(find.byKey(const Key('successDashboardButton')), findsOneWidget);
      expect(
        find.text('Your registration has been submitted.'),
        findsOneWidget,
      );
      expect(
        find.text('Your KYC documents are being verified.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'You can browse the app, but taking jobs starts after your profile is approved.',
        ),
        findsOneWidget,
      );
      expect(find.text('Step 6 of 6'), findsNothing);
      expect(find.byKey(const Key('continueButton')), findsNothing);
      expect(find.byKey(const Key('continueLaterButton')), findsNothing);

      await tester.tap(find.byKey(const Key('successDoneButton')));
      await tester.pumpAndSettle();

      expect(find.byType(IndividualTechnicianRegistrationScreen), findsNothing);
      expect(find.byType(_BackHost), findsOneWidget);
    });

    testWidgets('continue later saves a draft that is restored on reopen', (
      tester,
    ) async {
      final lookup = FakePincodeLookup(result: _singleOfficeResult);
      await pushWizard(tester, lookup: lookup);

      await _enter(tester, const Key('fullNameField'), 'Draft User');
      await tester.tap(find.byKey(const Key('continueLaterButton')));
      await tester.pumpAndSettle();

      expect(find.text('Draft saved. You can continue later.'), findsOneWidget);
      expect(find.byType(IndividualTechnicianRegistrationScreen), findsNothing);
      await _settleSnackbars(tester);

      await pushWizard(tester, lookup: lookup);

      expect(
        find.text('Draft restored. Finish the remaining steps.'),
        findsOneWidget,
      );
      final nameField = tester.widget<TextField>(
        find.byKey(const Key('fullNameField')),
      );
      expect(nameField.controller!.text, 'Draft User');
      expect(find.text('Step 1 of 6'), findsOneWidget);
      await _settleSnackbars(tester);
    });

    testWidgets('renders Hindi translations', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        locale: const Locale('hi'),
      );

      expect(find.text('व्यक्तिगत तकनीशियन पंजीकरण'), findsOneWidget);
      expect(find.text('आपकी जानकारी'), findsWidgets);
      expect(find.text('चरण 1 / 6'), findsOneWidget);
      expect(find.text('बाद में जारी रखें'), findsOneWidget);
      expect(find.text('जारी रखें'), findsOneWidget);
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
