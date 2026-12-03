/// Status of a PIN code (pincode) location lookup.
enum PincodeLookupStatus {
  success,
  invalidPin,
  notFound,
  networkFailure,
  apiFailure,
}

/// One post office returned for a PIN code.
class PincodePostOffice {
  const PincodePostOffice({
    required this.name,
    required this.district,
    required this.state,
  });

  final String name;
  final String district;
  final String state;
}

/// Result of a PIN code lookup.
class PincodeLookupResult {
  const PincodeLookupResult.success({
    required this.state,
    required this.district,
    required this.postOffices,
  }) : status = PincodeLookupStatus.success,
       errorMessage = null;

  const PincodeLookupResult.failure(this.status, {this.errorMessage})
    : state = null,
      district = null,
      postOffices = const <PincodePostOffice>[];

  final PincodeLookupStatus status;
  final String? state;
  final String? district;
  final List<PincodePostOffice> postOffices;
  final String? errorMessage;

  bool get isSuccess => status == PincodeLookupStatus.success;
}

/// Looks up Indian PIN codes against a real postal service data source.
///
/// Kept behind an interface so the implementation can later be replaced
/// by the Sabsudhrega backend without touching the UI.
abstract class PincodeLookupRepository {
  Future<PincodeLookupResult> lookup(String pincode);

  void close() {}
}
