class CustomerAddress {
  const CustomerAddress({
    required this.label,
    required this.state,
    required this.city,
    required this.area,
    required this.pincode,
    this.house = '',
    this.building = '',
    this.street = '',
    this.landmark = '',
    this.fullAddress = '',
    this.isDefault = false,
  });

  final String label;
  final String state;
  final String city;
  final String area;
  final String pincode;
  final String house;
  final String building;
  final String street;
  final String landmark;
  final String fullAddress;
  final bool isDefault;

  String get display {
    final parts = <String>[
      area,
      city,
      state,
      pincode,
    ].where((value) => value.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  String get streetLine {
    final parts = <String>[
      house,
      building,
      street,
      landmark,
    ].where((value) => value.trim().isNotEmpty).toList();
    return parts.join(', ');
  }
}

class ServiceLocation {
  const ServiceLocation({
    required this.state,
    required this.city,
    required this.area,
    required this.pincode,
    required this.source,
  });

  final String state;
  final String city;
  final String area;
  final String pincode;
  final String source;

  String get display {
    final parts = <String>[
      area,
      city,
      state,
      pincode,
    ].where((value) => value.trim().isNotEmpty).toList();
    return parts.join(', ');
  }
}

class CustomerRegistrationData {
  const CustomerRegistrationData({
    required this.fullName,
    this.verifiedMobile,
    this.verifiedEmail,
    required this.savedAddresses,
    this.currentServiceLocation,
  });

  final String fullName;
  final String? verifiedMobile;
  final String? verifiedEmail;
  final List<CustomerAddress> savedAddresses;
  final ServiceLocation? currentServiceLocation;
}
