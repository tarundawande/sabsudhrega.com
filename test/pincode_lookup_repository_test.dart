import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sabsudhrega_frontend/features/auth/data/postal_pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';

void main() {
  String successBody({bool emptyOffices = false}) {
    return jsonEncode(<Map<String, Object?>>[
      <String, Object?>{
        'Message': 'Number of Pincode(s) found: 3',
        'Status': 'Success',
        'PostOffice': emptyOffices
            ? <Map<String, String>>[]
            : <Map<String, String>>[
                <String, String>{
                  'Name': 'Kothrud',
                  'District': 'Pune',
                  'State': 'Maharashtra',
                },
                <String, String>{
                  'Name': 'Karve Nagar',
                  'District': 'Pune',
                  'State': 'Maharashtra',
                },
                <String, String>{
                  'Name': 'Suncity',
                  'District': 'Pune',
                  'State': 'Maharashtra',
                },
              ],
      },
    ]);
  }

  group('PostalPincodeLookupRepository', () {
    test(
      'rejects PIN codes that are not exactly 6 digits without a request',
      () async {
        var requested = false;
        final repository = PostalPincodeLookupRepository(
          client: MockClient((request) async {
            requested = true;
            return http.Response('[]', 200);
          }),
        );

        for (final pin in <String>[
          '',
          '12345',
          '1234567',
          '12345a',
          'abcdef',
        ]) {
          final result = await repository.lookup(pin);
          expect(result.status, PincodeLookupStatus.invalidPin, reason: pin);
        }
        expect(requested, isFalse);
        repository.close();
      },
    );

    test(
      'returns state, district and all post offices for a valid PIN',
      () async {
        final repository = PostalPincodeLookupRepository(
          client: MockClient((request) async {
            expect(
              request.url.toString(),
              'https://api.postalpincode.in/pincode/411014',
            );
            return http.Response(successBody(), 200);
          }),
        );

        final result = await repository.lookup('411014');

        expect(result.isSuccess, isTrue);
        expect(result.state, 'Maharashtra');
        expect(result.district, 'Pune');
        expect(result.postOffices, hasLength(3));
        expect(result.postOffices.first.name, 'Kothrud');
        repository.close();
      },
    );

    test('maps an Invalid Pincode response to invalidPin', () async {
      final repository = PostalPincodeLookupRepository(
        client: MockClient((request) async {
          return http.Response(
            '[{"Message":"Invalid Pincode","Status":"Error"}]',
            200,
          );
        }),
      );

      final result = await repository.lookup('000000');
      expect(result.status, PincodeLookupStatus.invalidPin);
      repository.close();
    });

    test('maps a Success response without post offices to notFound', () async {
      final repository = PostalPincodeLookupRepository(
        client: MockClient((request) async {
          return http.Response(successBody(emptyOffices: true), 200);
        }),
      );

      final result = await repository.lookup('411014');
      expect(result.status, PincodeLookupStatus.notFound);
      repository.close();
    });

    test('maps a thrown network error to networkFailure', () async {
      final repository = PostalPincodeLookupRepository(
        client: MockClient((request) async {
          throw http.ClientException('Connection refused');
        }),
      );

      final result = await repository.lookup('411014');
      expect(result.status, PincodeLookupStatus.networkFailure);
      repository.close();
    });

    test('maps a server error status to apiFailure', () async {
      final repository = PostalPincodeLookupRepository(
        client: MockClient((request) async {
          return http.Response('Internal Server Error', 500);
        }),
      );

      final result = await repository.lookup('411014');
      expect(result.status, PincodeLookupStatus.apiFailure);
      repository.close();
    });

    test('maps an unparsable response body to apiFailure', () async {
      final repository = PostalPincodeLookupRepository(
        client: MockClient((request) async {
          return http.Response('<html>not json</html>', 200);
        }),
      );

      final result = await repository.lookup('411014');
      expect(result.status, PincodeLookupStatus.apiFailure);
      repository.close();
    });

    test('trims whitespace around the PIN code before requesting', () async {
      final repository = PostalPincodeLookupRepository(
        client: MockClient((request) async {
          expect(request.url.path, '/pincode/411014');
          return http.Response(successBody(), 200);
        }),
      );

      final result = await repository.lookup(' 411014 ');
      expect(result.isSuccess, isTrue);
      repository.close();
    });
  });
}
