import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/company_registration_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/company_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';

CompanyRegistrationData _data({String name = 'Local Company'}) =>
    CompanyRegistrationData(
      company: CompanyProfile(
        registeredName: name,
        displayName: 'Local Display',
        website: 'https://local.example',
      ),
      authorizedPerson: const AuthorizedRepresentative(
        fullName: 'Authorised Person',
        verifiedMobile: '+919999999999',
        verifiedEmail: 'company@example.com',
      ),
      branches: const <CompanyBranch>[
        CompanyBranch(
          id: 'branch-1',
          name: 'Head Office',
          isPrimary: true,
          address: CustomerAddress(
            label: 'office',
            state: 'Maharashtra',
            city: 'Pune',
            area: 'Kothrud',
            pincode: '411038',
            fullAddress: '12 Main Road, Kothrud, Pune',
          ),
        ),
      ],
      coverageAreas: const <ServiceCoverageArea>[
        ServiceCoverageArea(
          id: 'coverage-1',
          state: 'Maharashtra',
          city: 'Pune',
          area: 'Kothrud',
          pincode: '411038',
        ),
      ],
      kyc: CompanyKycDetails(
        companyPan: 'ABCDE1234F',
        gstin: '27ABCDE1234F1Z5',
        documents: <CompanyKycDocument>[
          CompanyKycDocument(
            type: CompanyKycDocumentType.registrationCertificate,
            media: PickedMedia(
              name: 'certificate.pdf',
              bytes: Uint8List.fromList(<int>[1, 2, 3]),
              mimeType: 'application/pdf',
            ),
          ),
        ],
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test(
    'company submission persists idempotently and restores session/profile',
    () async {
      const repository = CompanyRegistrationRepository();
      final data = _data();

      final first = await repository.submit(data);
      final second = await repository.submit(data);

      expect(second.accountId, first.accountId);
      expect((await repository.list()), hasLength(1));
      final account = await DemoSessionStore.load();
      expect(account?.id, first.accountId);
      expect(account?.displayName, 'Local Display');
      final details = DemoProfileStore.details(account!);
      expect(details.address, '12 Main Road, Kothrud, Pune');
      expect(details.documents, contains('certificate.pdf'));
    },
  );

  test('company registration payload round trips safe KYC metadata', () {
    final restored = CompanyRegistrationData.fromJson(_data().toJson());

    expect(restored.company.website, 'https://local.example');
    expect(restored.kyc.companyPan, 'ABCDE1234F');
    expect(restored.kyc.documents.single.fileName, 'certificate.pdf');
    expect(restored.kyc.documents.single.media.bytes, isEmpty);
  });
}
