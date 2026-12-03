import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';

/// Looks up an Indian PIN code using the public India Post PIN code API
/// (`https://api.postalpincode.in`).
///
/// The HTTP client and endpoint are injectable so tests (and later the
/// Sabsudhrega backend) can replace them without changing any caller.
class PostalPincodeLookupRepository implements PincodeLookupRepository {
  PostalPincodeLookupRepository({
    http.Client? client,
    this.endpoint = defaultEndpoint,
    this.timeout = const Duration(seconds: 12),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  static const String defaultEndpoint = 'https://api.postalpincode.in/pincode';

  final http.Client _client;
  final bool _ownsClient;
  final String endpoint;
  final Duration timeout;

  @override
  Future<PincodeLookupResult> lookup(String pincode) async {
    final trimmed = pincode.trim();
    if (!RegExp(r'^[0-9]{6}$').hasMatch(trimmed)) {
      return const PincodeLookupResult.failure(PincodeLookupStatus.invalidPin);
    }

    final uri = Uri.parse('$endpoint/$trimmed');
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      return const PincodeLookupResult.failure(
        PincodeLookupStatus.networkFailure,
      );
    } catch (_) {
      return const PincodeLookupResult.failure(
        PincodeLookupStatus.networkFailure,
      );
    }

    if (response.statusCode != 200) {
      return const PincodeLookupResult.failure(PincodeLookupStatus.apiFailure);
    }

    return _parse(response.body);
  }

  PincodeLookupResult _parse(String body) {
    Object? decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      return const PincodeLookupResult.failure(PincodeLookupStatus.apiFailure);
    }

    if (decoded is! List || decoded.isEmpty || decoded.first is! Map) {
      return const PincodeLookupResult.failure(PincodeLookupStatus.apiFailure);
    }

    final entry = Map<String, dynamic>.from(decoded.first as Map);
    final status = entry['Status']?.toString();

    if (status != 'Success') {
      final message = entry['Message']?.toString() ?? '';
      if (message.toLowerCase().contains('invalid')) {
        return const PincodeLookupResult.failure(
          PincodeLookupStatus.invalidPin,
        );
      }
      return PincodeLookupResult.failure(
        PincodeLookupStatus.notFound,
        errorMessage: message.isEmpty ? null : message,
      );
    }

    final rawOffices = entry['PostOffice'];
    if (rawOffices is! List) {
      return const PincodeLookupResult.failure(PincodeLookupStatus.notFound);
    }

    final offices = <PincodePostOffice>[];
    for (final raw in rawOffices) {
      if (raw is! Map) {
        continue;
      }
      final name = raw['Name']?.toString().trim() ?? '';
      if (name.isEmpty) {
        continue;
      }
      offices.add(
        PincodePostOffice(
          name: name,
          district: raw['District']?.toString().trim() ?? '',
          state: raw['State']?.toString().trim() ?? '',
        ),
      );
    }

    if (offices.isEmpty) {
      return const PincodeLookupResult.failure(PincodeLookupStatus.notFound);
    }

    return PincodeLookupResult.success(
      state: offices.first.state,
      district: offices.first.district,
      postOffices: offices,
    );
  }

  @override
  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
