import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/individual_customer_registration_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class _FakePincodeLookup implements PincodeLookupRepository {
  _FakePincodeLookup({this.result, this.pending, this.handler});

  PincodeLookupResult? result;
  Completer<PincodeLookupResult>? pending;
  Future<PincodeLookupResult> Function(String pincode)? handler;

  int calls = 0;
  final List<String> requested = <String>[];

  @override
  Future<PincodeLookupResult> lookup(String pincode) async {
    calls++;
    requested.add(pincode);
    if (handler != null) {
      return handler!(pincode);
    }
    if (pending != null) {
      return pending!.future;
    }
    return result ??
        const PincodeLookupResult.failure(PincodeLookupStatus.apiFailure);
  }

  @override
  void close() {}
}

const List<PincodePostOffice> _singleOffice = <PincodePostOffice>[
  PincodePostOffice(name: 'Kothrud', district: 'Pune', state: 'Maharashtra'),
];

const List<PincodePostOffice> _multiOffices = <PincodePostOffice>[
  PincodePostOffice(name: 'Kothrud', district: 'Pune', state: 'Maharashtra'),
  PincodePostOffice(
    name: 'Karve Nagar',
    district: 'Pune',
    state: 'Maharashtra',
  ),
];

PincodeLookupResult _success(List<PincodePostOffice> offices) {
  return PincodeLookupResult.success(
    state: offices.first.state,
    district: offices.first.district,
    postOffices: offices,
  );
}

Future<void> pumpForm(
  WidgetTester tester, {
  PincodeLookupRepository? lookup,
  String? mobile,
  String? email,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: IndividualCustomerRegistrationScreen(
        verifiedMobile: mobile,
        verifiedEmail: email,
        pincodeLookup: lookup,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, Key key, String value) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(key), value);
  await tester.pump();
}

Future<void> _lookupSingle(WidgetTester tester, _FakePincodeLookup fake) async {
  await _enter(tester, const Key('pincodeField'), '411014');
  await tester.pumpAndSettle();
  expect(fake.calls, 1);
}

Future<void> _saveAddress(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('saveAddressButton')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('saveAddressButton')));
  await tester.pumpAndSettle();
}

void main() {
  group('IndividualCustomerRegistrationScreen', () {
    testWidgets('shows the verified mobile with a badge and no email row', (
      tester,
    ) async {
      await pumpForm(tester, mobile: '+919000000000');

      expect(find.text('+919000000000'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.text('Verified Email'), findsNothing);
      expect(find.text('Not available'), findsNothing);
    });

    testWidgets(
      'shows the verified email with a badge when only email exists',
      (tester) async {
        await pumpForm(tester, email: 'ravi@example.com');

        expect(find.text('ravi@example.com'), findsOneWidget);
        expect(find.text('Verified'), findsOneWidget);
        expect(find.text('Verified Mobile Number'), findsNothing);
      },
    );

    testWidgets(
      'review button stays disabled until name and address are valid',
      (tester) async {
        final fake = _FakePincodeLookup(result: _success(_singleOffice));
        await pumpForm(tester, lookup: fake);

        final button = tester.widget<ElevatedButton>(
          find.byKey(const Key('reviewButton')),
        );
        expect(button.onPressed, isNull);

        await _enter(tester, const Key('fullNameField'), 'R');
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ElevatedButton>(find.byKey(const Key('reviewButton')))
              .onPressed,
          isNull,
        );

        await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ElevatedButton>(find.byKey(const Key('reviewButton')))
              .onPressed,
          isNull,
          reason: 'address has not been saved yet',
        );
      },
    );

    testWidgets('starts the PIN lookup only after exactly 6 digits', (
      tester,
    ) async {
      final fake = _FakePincodeLookup(result: _success(_singleOffice));
      await pumpForm(tester, lookup: fake);

      await _enter(tester, const Key('pincodeField'), '41101');
      await tester.pumpAndSettle();
      expect(fake.calls, 0);

      await _enter(tester, const Key('pincodeField'), '411014');
      await tester.pumpAndSettle();
      expect(fake.calls, 1);
      expect(fake.requested, ['411014']);
    });

    testWidgets(
      'does not fire a duplicate request for the same completed PIN',
      (tester) async {
        final fake = _FakePincodeLookup(result: _success(_singleOffice));
        await pumpForm(tester, lookup: fake);

        await _enter(tester, const Key('pincodeField'), '411014');
        await tester.pumpAndSettle();
        expect(fake.calls, 1);

        await tester.enterText(find.byKey(const Key('pincodeField')), '411014');
        await tester.pumpAndSettle();
        expect(fake.calls, 1);
      },
    );

    testWidgets('shows a loading indicator while the lookup is running', (
      tester,
    ) async {
      final fake = _FakePincodeLookup(
        pending: Completer<PincodeLookupResult>(),
      );
      await pumpForm(tester, lookup: fake);

      await tester.ensureVisible(find.byKey(const Key('pincodeField')));
      await tester.enterText(find.byKey(const Key('pincodeField')), '411014');
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byKey(const Key('houseField')), findsNothing);

      fake.pending!.complete(_success(_singleOffice));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('houseField')), findsOneWidget);
    });

    testWidgets('populates read-only state, district and post office', (
      tester,
    ) async {
      final fake = _FakePincodeLookup(result: _success(_singleOffice));
      await pumpForm(tester, lookup: fake);
      await _lookupSingle(tester, fake);

      final state = tester.widget<TextField>(
        find.byKey(const Key('stateField')),
      );
      final district = tester.widget<TextField>(
        find.byKey(const Key('districtField')),
      );
      final postOffice = tester.widget<TextField>(
        find.byKey(const Key('postOfficeField')),
      );

      expect(state.readOnly, isTrue);
      expect(state.controller!.text, 'Maharashtra');
      expect(district.readOnly, isTrue);
      expect(district.controller!.text, 'Pune');
      expect(postOffice.readOnly, isTrue);
      expect(postOffice.controller!.text, 'Kothrud');
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(3));
    });

    testWidgets('offers a dropdown when several post offices are returned', (
      tester,
    ) async {
      final fake = _FakePincodeLookup(result: _success(_multiOffices));
      await pumpForm(tester, lookup: fake);
      await _lookupSingle(tester, fake);

      expect(find.byKey(const Key('postOfficeDropdown')), findsOneWidget);
      expect(find.byKey(const Key('postOfficeField')), findsNothing);
      expect(find.text('Select Post Office / Area'), findsOneWidget);

      await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
      await _enter(tester, const Key('houseField'), '12A');
      await _enter(tester, const Key('streetField'), 'Main Road');
      await _saveAddress(tester);

      expect(find.text('Select your Post Office / Area.'), findsOneWidget);
      expect(find.text('Kothrud, Pune, Maharashtra, 411014'), findsNothing);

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

      await _saveAddress(tester);
      expect(find.text('Select your Post Office / Area.'), findsNothing);
      expect(
        find.text('Karve Nagar, Pune, Maharashtra, 411014'),
        findsOneWidget,
      );
    });

    testWidgets('shows an understandable error for an unknown PIN code', (
      tester,
    ) async {
      final fake = _FakePincodeLookup(
        result: const PincodeLookupResult.failure(PincodeLookupStatus.notFound),
      );
      await pumpForm(tester, lookup: fake);

      await _enter(tester, const Key('pincodeField'), '000000');
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No post office found for this PIN code. Check the PIN code and try again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('houseField')), findsNothing);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets(
      'network failure shows a retry option that re-runs the lookup',
      (tester) async {
        var attempt = 0;
        final fake = _FakePincodeLookup(
          handler: (pin) async {
            attempt++;
            if (attempt == 1) {
              return const PincodeLookupResult.failure(
                PincodeLookupStatus.networkFailure,
              );
            }
            return _success(_singleOffice);
          },
        );
        await pumpForm(tester, lookup: fake);

        await _enter(tester, const Key('pincodeField'), '411014');
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Network error. Check your internet connection and try again.',
          ),
          findsOneWidget,
        );
        expect(find.text('Retry'), findsOneWidget);

        await tester.ensureVisible(find.text('Retry'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(fake.calls, 2);
        expect(find.byKey(const Key('houseField')), findsOneWidget);
        expect(find.text('Retry'), findsNothing);
      },
    );

    testWidgets('requires house and street address before saving', (
      tester,
    ) async {
      final fake = _FakePincodeLookup(result: _success(_singleOffice));
      await pumpForm(tester, lookup: fake);

      await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
      await _lookupSingle(tester, fake);
      await _saveAddress(tester);

      expect(
        find.text('House / Flat / Door Number is required.'),
        findsOneWidget,
      );
      expect(
        find.text('Street / Road / Locality is required.'),
        findsOneWidget,
      );
      expect(find.text('Kothrud, Pune, Maharashtra, 411014'), findsNothing);

      await _enter(tester, const Key('houseField'), '12A');
      await _enter(tester, const Key('streetField'), 'MG Road');
      await _saveAddress(tester);

      expect(find.text('Kothrud, Pune, Maharashtra, 411014'), findsOneWidget);
      expect(
        tester
            .widget<ElevatedButton>(find.byKey(const Key('reviewButton')))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets(
      'review screen lists every value and Edit returns to the form',
      (tester) async {
        final fake = _FakePincodeLookup(result: _success(_singleOffice));
        await pumpForm(tester, lookup: fake);

        await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
        await _lookupSingle(tester, fake);
        await _enter(tester, const Key('houseField'), '12A');
        await _enter(tester, const Key('buildingField'), 'Sun Apartments');
        await _enter(tester, const Key('streetField'), 'MG Road');
        await _enter(tester, const Key('landmarkField'), 'Near Temple');
        await _saveAddress(tester);

        await tester.ensureVisible(find.byKey(const Key('reviewButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('reviewButton')));
        await tester.pumpAndSettle();

        expect(find.byType(RegistrationReviewScreen), findsOneWidget);
        expect(find.text('Ravi Kumar'), findsOneWidget);
        expect(find.text('411014'), findsOneWidget);
        expect(find.text('Kothrud'), findsOneWidget);
        expect(find.text('Pune'), findsOneWidget);
        expect(find.text('Maharashtra'), findsOneWidget);
        expect(find.text('12A'), findsOneWidget);
        expect(find.text('Sun Apartments'), findsOneWidget);
        expect(find.text('MG Road'), findsOneWidget);
        expect(find.text('Near Temple'), findsOneWidget);

        final continueButton = tester.widget<ElevatedButton>(
          find.byKey(const Key('reviewContinueButton')),
        );
        expect(continueButton.onPressed, isNotNull);

        await tester.ensureVisible(find.byKey(const Key('editReviewButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('editReviewButton')));
        await tester.pumpAndSettle();

        expect(find.byType(RegistrationReviewScreen), findsNothing);
        expect(
          find.byType(IndividualCustomerRegistrationScreen),
          findsOneWidget,
        );
        expect(find.text('Ravi Kumar'), findsOneWidget);
      },
    );

    testWidgets(
      'review Continue stays disabled when required data is missing',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RegistrationReviewScreen(
              data: const CustomerRegistrationData(
                fullName: 'Ravi Kumar',
                verifiedMobile: '+919000000000',
                savedAddresses: <CustomerAddress>[
                  CustomerAddress(
                    label: 'home',
                    state: 'Maharashtra',
                    city: 'Pune',
                    area: 'Kothrud',
                    pincode: '411014',
                    house: '12A',
                    street: '',
                    isDefault: true,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<ElevatedButton>(
                find.byKey(const Key('reviewContinueButton')),
              )
              .onPressed,
          isNull,
        );
      },
    );

    testWidgets('saved address and current service location stay separate', (
      tester,
    ) async {
      final fake = _FakePincodeLookup(result: _success(_singleOffice));
      await pumpForm(tester, lookup: fake);

      await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
      await _lookupSingle(tester, fake);
      await _enter(tester, const Key('houseField'), '12A');
      await _enter(tester, const Key('streetField'), 'MG Road');
      await _saveAddress(tester);

      expect(find.text('Kothrud, Pune, Maharashtra, 411014'), findsOneWidget);

      await tester.ensureVisible(find.text('Choose Saved Address'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose Saved Address'));
      await tester.pumpAndSettle();

      final dropdown = find.byType(DropdownButtonFormField<int>);
      expect(dropdown, findsOneWidget);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('savedAddressOption_0')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      // Service location is now set, saved address must be untouched.
      expect(find.text('Change Location'), findsOneWidget);
      expect(find.text('Kothrud, Pune, Maharashtra, 411014'), findsWidgets);

      await tester.tap(find.text('Change Location'));
      await tester.pumpAndSettle();

      expect(find.text('Change Location'), findsNothing);
      expect(find.text('12A, MG Road'), findsOneWidget);
      expect(
        tester
            .widget<ElevatedButton>(find.byKey(const Key('reviewButton')))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('small screen shows the whole flow without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fake = _FakePincodeLookup(result: _success(_singleOffice));
      await pumpForm(tester, lookup: fake);

      expect(find.text('Your Address'), findsOneWidget);
      expect(
        find.text('Enter your PIN code to find your location automatically.'),
        findsOneWidget,
      );

      await _enter(tester, const Key('fullNameField'), 'Ravi Kumar');
      await _lookupSingle(tester, fake);
      await _enter(tester, const Key('houseField'), '12A');
      await _enter(tester, const Key('streetField'), 'MG Road');
      await _saveAddress(tester);

      expect(
        tester
            .widget<ElevatedButton>(find.byKey(const Key('reviewButton')))
            .onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders the Hindi translations', (tester) async {
      await pumpForm(tester, locale: const Locale('hi'));

      expect(find.text('आपकी जानकारी'), findsOneWidget);
      expect(find.text('आपका पता'), findsOneWidget);
      expect(
        find.text('स्वतः स्थान खोजने के लिए अपना PIN कोड दर्ज करें।'),
        findsOneWidget,
      );
      expect(find.text('पंजीकरण की समीक्षा करें'), findsOneWidget);
    });
  });
}
