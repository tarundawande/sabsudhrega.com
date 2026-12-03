import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/service_provider_company_registration_screen.dart';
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

  @override
  Future<PickedMedia?> pickPhoto({required PhotoSource source}) async {
    photoCalls++;
    if (photoQueue.isEmpty) return null;
    return photoQueue.removeAt(0);
  }

  @override
  Future<PickedMedia?> pickDocument() async {
    documentCalls++;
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
      home: ServiceProviderCompanyRegistrationScreen(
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
      builder: (_) => ServiceProviderCompanyRegistrationScreen(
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

Future<void> _settleSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _advanceToAuthorized(WidgetTester tester) async {
  await _enter(
    tester,
    const Key('registeredCompanyNameField'),
    'Acme Services Pvt Ltd',
  );
  await _tapContinue(tester);
}

Future<void> _advanceToServices(WidgetTester tester) async {
  await _advanceToAuthorized(tester);
  await _enter(
    tester,
    const Key('authorizedPersonFullNameField'),
    'Ravi Kumar',
  );
  await _tapContinue(tester);
}

Future<void> _advanceToBranches(WidgetTester tester) async {
  await _advanceToServices(tester);
  await tester.ensureVisible(find.text('Plumbing & Sanitary'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Plumbing & Sanitary'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('subcategory_plumbing-leak')));
  await tester.pumpAndSettle();
  await _tapContinue(tester);
}

Future<void> _fillBranch(WidgetTester tester) async {
  await _enter(tester, const Key('branchNameField'), 'Head Office');
  await _enter(tester, const Key('branchpincodeField'), '411038');
  // wait for lookup
  await tester.pumpAndSettle();
  await _enter(tester, const Key('branchHouseField'), '12');
  await _enter(tester, const Key('branchStreetField'), 'Main Road');
}

Future<void> _saveBranch(WidgetTester tester) async {
  final btn = find.byKey(const Key('saveBranchButton'));
  await tester.ensureVisible(btn);
  await tester.pumpAndSettle();
  await tester.tap(btn);
  await tester.pumpAndSettle();
}

Future<void> _addBranchCoverage(WidgetTester tester) async {
  // coverage form toggle
  final toggle = find.byKey(const Key('toggleCoverageFormButton'));
  await tester.ensureVisible(toggle);
  await tester.pumpAndSettle();
  await tester.tap(toggle);
  await tester.pumpAndSettle();
  await _enter(tester, const Key('coveragepincodeField'), '411038');
  await tester.pumpAndSettle();
  final add = find.byKey(const Key('addCoverageButton'));
  await tester.ensureVisible(add);
  await tester.pumpAndSettle();
  await tester.tap(add);
  await tester.pumpAndSettle();
}

Future<void> _advanceToTeams(WidgetTester tester) async {
  await _advanceToBranches(tester);
  await tester.ensureVisible(find.byKey(const Key('addBranchButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('addBranchButton')));
  await tester.pumpAndSettle();
  await _fillBranch(tester);
  await _saveBranch(tester);
  await _addBranchCoverage(tester);
  await _tapContinue(tester);
}

Future<void> _advanceToKyc(WidgetTester tester) async {
  await _advanceToTeams(tester);
  // skip teams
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

  group('ServiceProviderCompanyRegistrationScreen', () {
    testWidgets('shows company step with progress and continue later', (
      tester,
    ) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        mobile: '+919999999999',
        email: 'acme@example.com',
      );

      expect(
        find.text('Service Provider Company Registration'),
        findsOneWidget,
      );
      expect(find.text('Company Basic Details'), findsWidgets);
      expect(find.text('Step 1 of 7'), findsOneWidget);
      expect(
        find.byKey(const Key('registeredCompanyNameField')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('continueLaterButton')), findsOneWidget);
      expect(find.byKey(const Key('backButton')), findsNothing);
    });

    testWidgets('validates company name before advancing', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _tapContinue(tester);
      expect(find.text('Company name is required.'), findsOneWidget);
      expect(find.text('Step 1 of 7'), findsOneWidget);

      await _enter(tester, const Key('registeredCompanyNameField'), 'A');
      await _tapContinue(tester);
      expect(
        find.text('Enter your full name (at least 2 characters).'),
        findsOneWidget,
      );

      await _enter(
        tester,
        const Key('registeredCompanyNameField'),
        'Acme Services Pvt Ltd',
      );
      await _tapContinue(tester);
      expect(find.text('Authorized Person Details'), findsWidgets);
      expect(find.text('Step 2 of 7'), findsOneWidget);
    });

    testWidgets('business type dropdown and optional fields', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _enter(tester, const Key('registeredCompanyNameField'), 'Acme');
      await _enter(tester, const Key('yearOfEstablishmentField'), '2015');
      await _enter(tester, const Key('websiteField'), 'https://acme.example');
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
      expect(find.text('Select Services'), findsWidgets);
    });

    testWidgets('verified contacts shown read-only', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        mobile: '+919999999999',
        email: 'acme@example.com',
      );

      await _advanceToAuthorized(tester);
      expect(find.text('+919999999999'), findsOneWidget);
      expect(find.text('acme@example.com'), findsOneWidget);
    });

    testWidgets('services require category and subcategory', (tester) async {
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

      await tester.ensureVisible(find.text('Plumbing & Sanitary'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plumbing & Sanitary'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('subcategory_plumbing-leak')));
      await tester.pumpAndSettle();
      await _tapContinue(tester);
      expect(find.text('Branches & Work Locations'), findsWidgets);
    });

    testWidgets('catalogue search filters', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _advanceToServices(tester);
      await _enter(tester, const Key('serviceSearchField'), 'zzz');
      expect(find.text('No services match your search.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('clearServiceSearchButton')));
      await tester.pumpAndSettle();
      expect(find.text('Plumbing & Sanitary'), findsOneWidget);
    });

    testWidgets('branches required and primary required', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _advanceToBranches(tester);
      // no branch added
      await _tapContinue(tester);
      expect(find.text('Add at least one branch.'), findsOneWidget);

      // add a non-primary branch
      await tester.ensureVisible(find.byKey(const Key('addBranchButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addBranchButton')));
      await tester.pumpAndSettle();
      await _fillBranch(tester);
      // uncheck primary
      await tester.tap(find.byKey(const Key('branchPrimaryCheckbox')));
      await tester.pumpAndSettle();
      await _saveBranch(tester);
      await _tapContinue(tester);
      expect(find.text('Mark one branch as primary.'), findsOneWidget);
    });

    testWidgets('add branch, coverage, and continue', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _advanceToBranches(tester);
      await tester.ensureVisible(find.byKey(const Key('addBranchButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addBranchButton')));
      await tester.pumpAndSettle();
      await _fillBranch(tester);
      await _saveBranch(tester);
      expect(find.text('Head Office'), findsOneWidget);

      await _addBranchCoverage(tester);
      expect(find.text('Kothrud, Pune, Maharashtra, 411038'), findsWidgets);

      await _tapContinue(tester);
      expect(find.text('Teams & Workforce Setup'), findsWidgets);
    });

    testWidgets('teams optional skip', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _advanceToTeams(tester);
      expect(find.text('Teams & Workforce Setup'), findsWidgets);
      await _tapContinue(tester);
      expect(find.text('Company KYC & Documents'), findsWidgets);
    });

    testWidgets('add team with specializations and leader', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
      );

      await _advanceToTeams(tester);
      await tester.ensureVisible(find.byKey(const Key('addTeamButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addTeamButton')));
      await tester.pumpAndSettle();
      await _enter(tester, const Key('teamNameField'), 'AC Installation Team');
      await tester.tap(find.byKey(const Key('teamSpec_plumbing-leak')));
      await tester.pumpAndSettle();
      await _enter(tester, const Key('teamLeaderNameField'), 'Lead Person');
      await tester.ensureVisible(find.byKey(const Key('saveTeamButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('saveTeamButton')));
      await tester.pumpAndSettle();

      expect(find.text('AC Installation Team'), findsOneWidget);
      expect(find.text('Tap & leak repair'), findsOneWidget);
    });

    testWidgets('kyc validates pan and required documents', (tester) async {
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
      expect(find.text('Company Basic Details'), findsWidgets);
      expect(find.text('Authorized Person Details'), findsWidgets);
      expect(find.text('Branches & Work Locations'), findsWidgets);
      expect(find.text('Teams & Workforce Setup'), findsWidgets);
      expect(find.text('Company KYC & Documents'), findsWidgets);
      for (int step = 0; step <= 5; step++) {
        expect(find.byKey(Key('editStep$step')), findsOneWidget);
      }

      await tester.ensureVisible(find.byKey(const Key('editStep2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('editStep2')));
      await tester.pumpAndSettle();
      expect(find.text('Select Services'), findsWidgets);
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
      expect(find.byKey(const Key('continueLaterButton')), findsNothing);

      await tester.tap(find.byKey(const Key('successDoneButton')));
      await tester.pumpAndSettle();
      expect(
        find.byType(ServiceProviderCompanyRegistrationScreen),
        findsNothing,
      );
      expect(find.byType(_BackHost), findsOneWidget);
    });

    testWidgets('continue later saves and restores draft', (tester) async {
      final lookup = FakePincodeLookup(result: _singleOfficeResult);
      await pushWizard(tester, lookup: lookup);

      await _enter(tester, const Key('registeredCompanyNameField'), 'Draft Co');
      await tester.tap(find.byKey(const Key('continueLaterButton')));
      await tester.pumpAndSettle();
      expect(find.text('Draft saved. You can continue later.'), findsOneWidget);
      expect(
        find.byType(ServiceProviderCompanyRegistrationScreen),
        findsNothing,
      );
      await _settleSnackbars(tester);

      await pushWizard(tester, lookup: lookup);
      expect(
        find.text('Draft restored. Finish the remaining steps.'),
        findsOneWidget,
      );
      final field = tester.widget<TextField>(
        find.byKey(const Key('registeredCompanyNameField')),
      );
      expect(field.controller!.text, 'Draft Co');
      await _settleSnackbars(tester);
    });

    testWidgets('renders Hindi translations', (tester) async {
      await pumpWizard(
        tester,
        lookup: FakePincodeLookup(result: _singleOfficeResult),
        locale: const Locale('hi'),
      );

      expect(find.text('सेवा प्रदाता कंपनी पंजीकरण'), findsOneWidget);
      expect(find.text('कंपनी की मूल जानकारी'), findsWidgets);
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
