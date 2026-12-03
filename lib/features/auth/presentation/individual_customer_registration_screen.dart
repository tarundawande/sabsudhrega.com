import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/demo_session_store.dart';
import '../../customer/presentation/individual_customer_dashboard.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/pincode_location_field.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/registration_form_widgets.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class IndividualCustomerRegistrationScreen extends StatefulWidget {
  const IndividualCustomerRegistrationScreen({
    super.key,
    this.verifiedMobile,
    this.verifiedEmail,
    this.pincodeLookup,
  });

  final String? verifiedMobile;
  final String? verifiedEmail;

  /// Injectable PIN code lookup service. When null, the public India Post
  /// PIN code API implementation is used.
  final PincodeLookupRepository? pincodeLookup;

  @override
  State<IndividualCustomerRegistrationScreen> createState() =>
      _IndividualCustomerRegistrationScreenState();
}

class _IndividualCustomerRegistrationScreenState
    extends State<IndividualCustomerRegistrationScreen> {
  final TextEditingController _fullNameController = TextEditingController();

  final TextEditingController _houseController = TextEditingController();
  final TextEditingController _buildingController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();

  final TextEditingController _serviceStateController = TextEditingController();
  final TextEditingController _serviceCityController = TextEditingController();
  final TextEditingController _serviceAreaController = TextEditingController();
  final TextEditingController _servicePincodeController =
      TextEditingController();

  /// Owns the shared PIN code lookup field so its state can be cleared after
  /// an address has been saved.
  final GlobalKey<PincodeLocationFieldState> _pinFieldKey =
      GlobalKey<PincodeLocationFieldState>();
  PincodeLookupSnapshot _pinLookup = const PincodeLookupSnapshot();
  String? _resolvedLookupPin;

  String? _fullNameError;
  String? _houseError;
  String? _streetError;
  String? _postOfficeError;

  String _addressLabel = 'home';
  bool _isDefaultAddress = false;
  final List<CustomerAddress> _savedAddresses = <CustomerAddress>[];
  ServiceLocation? _currentServiceLocation;
  int _locationMode = 0;
  int? _selectedSavedAddressIndex;

  @override
  void dispose() {
    _fullNameController.dispose();
    _houseController.dispose();
    _buildingController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _serviceStateController.dispose();
    _serviceCityController.dispose();
    _serviceAreaController.dispose();
    _servicePincodeController.dispose();
    super.dispose();
  }

  bool get _isFullNameValid => _fullNameController.text.trim().length >= 2;

  bool get _canContinue => _isFullNameValid && _savedAddresses.isNotEmpty;

  bool get _isPinLookupComplete => _pinLookup.isComplete;

  void _validateFullName() {
    final text = _fullNameController.text.trim();
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      if (text.isEmpty) {
        _fullNameError = l10n.fullNameRequired;
      } else if (text.length < 2) {
        _fullNameError = l10n.fullNameInvalidError;
      } else {
        _fullNameError = null;
      }
    });
  }

  /// Keeps the address form in sync with the shared PIN code lookup field:
  /// errors are cleared once the PIN resolves (or while it is incomplete) and
  /// street fields are emptied when a different PIN code is resolved.
  void _onPinLookupChanged(PincodeLookupSnapshot snapshot) {
    final resolvedPinChanged =
        snapshot.isComplete &&
        _resolvedLookupPin != null &&
        _resolvedLookupPin != snapshot.pin;
    if (snapshot.isComplete) {
      _resolvedLookupPin = snapshot.pin;
    }
    setState(() {
      _pinLookup = snapshot;
      if (!snapshot.isPinValid || snapshot.isComplete) {
        _houseError = null;
        _streetError = null;
        _postOfficeError = null;
      }
      if (snapshot.selectedPostOfficeIndex != null) {
        _postOfficeError = null;
      }
    });
    if (resolvedPinChanged) {
      _houseController.clear();
      _buildingController.clear();
      _streetController.clear();
      _landmarkController.clear();
    }
  }

  bool _validateAddressForm() {
    final l10n = AppLocalizations.of(context)!;
    if (_pinLookup.isLookingUp) {
      return false;
    }

    final pinValid = _pinFieldKey.currentState?.validate() ?? false;
    final snapshot = _pinLookup;
    final house = _houseController.text.trim();
    final street = _streetController.text.trim();

    setState(() {
      if (pinValid && snapshot.hasMultiplePostOffices) {
        _postOfficeError = snapshot.selectedPostOfficeIndex == null
            ? l10n.postOfficeRequiredError
            : null;
      } else {
        _postOfficeError = null;
      }

      _houseError = house.isEmpty ? l10n.houseNumberRequiredError : null;
      _streetError = street.isEmpty ? l10n.streetRequiredError : null;
    });

    return pinValid &&
        _postOfficeError == null &&
        _houseError == null &&
        _streetError == null;
  }

  void _saveAddress() {
    if (!_validateAddressForm()) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final shouldBeDefault = _isDefaultAddress || _savedAddresses.isEmpty;
    final house = _houseController.text.trim();
    final building = _buildingController.text.trim();
    final street = _streetController.text.trim();
    final landmark = _landmarkController.text.trim();
    final streetLine = <String>[
      house,
      building,
      street,
      landmark,
    ].where((value) => value.isNotEmpty).join(', ');

    final address = CustomerAddress(
      label: _addressLabel,
      state: _pinLookup.state,
      city: _pinLookup.district,
      area: _pinLookup.area,
      pincode: _pinLookup.pin,
      house: house,
      building: building,
      street: street,
      landmark: landmark,
      fullAddress: streetLine,
      isDefault: shouldBeDefault,
    );

    setState(() {
      final updated = shouldBeDefault
          ? _savedAddresses
                .map(
                  (item) => CustomerAddress(
                    label: item.label,
                    state: item.state,
                    city: item.city,
                    area: item.area,
                    pincode: item.pincode,
                    house: item.house,
                    building: item.building,
                    street: item.street,
                    landmark: item.landmark,
                    fullAddress: item.fullAddress,
                    isDefault: false,
                  ),
                )
                .toList()
          : List<CustomerAddress>.from(_savedAddresses);
      updated.add(address);
      _savedAddresses
        ..clear()
        ..addAll(updated);

      _houseController.clear();
      _buildingController.clear();
      _streetController.clear();
      _landmarkController.clear();
      _houseError = null;
      _streetError = null;
      _postOfficeError = null;
      _addressLabel = 'home';
      _isDefaultAddress = false;
    });

    // Resets the shared PIN lookup field (PIN, state, district and post
    // office) so the next address can be entered from scratch.
    _pinFieldKey.currentState?.clear();

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.addressSavedMessage)));
  }

  void _setDefault(int index) {
    setState(() {
      _savedAddresses.replaceRange(
        0,
        _savedAddresses.length,
        _savedAddresses.asMap().entries.map((entry) {
          final address = entry.value;
          return CustomerAddress(
            label: address.label,
            state: address.state,
            city: address.city,
            area: address.area,
            pincode: address.pincode,
            house: address.house,
            building: address.building,
            street: address.street,
            landmark: address.landmark,
            fullAddress: address.fullAddress,
            isDefault: entry.key == index,
          );
        }).toList(),
      );
    });
  }

  void _removeAddress(int index) {
    setState(() {
      _savedAddresses.removeAt(index);
      if (_savedAddresses.isNotEmpty &&
          !_savedAddresses.any((address) => address.isDefault)) {
        final first = _savedAddresses.first;
        _savedAddresses[0] = CustomerAddress(
          label: first.label,
          state: first.state,
          city: first.city,
          area: first.area,
          pincode: first.pincode,
          house: first.house,
          building: first.building,
          street: first.street,
          landmark: first.landmark,
          fullAddress: first.fullAddress,
          isDefault: true,
        );
      }
    });
  }

  void _useSavedAddressAsServiceLocation(int index) {
    final address = _savedAddresses[index];
    setState(() {
      _currentServiceLocation = ServiceLocation(
        state: address.state,
        city: address.city,
        area: address.area,
        pincode: address.pincode,
        source: 'saved',
      );
      _selectedSavedAddressIndex = index;
    });
  }

  void _useSearchedServiceLocation() {
    final l10n = AppLocalizations.of(context)!;
    final state = _serviceStateController.text.trim();
    final city = _serviceCityController.text.trim();
    final area = _serviceAreaController.text.trim();
    final pincode = _servicePincodeController.text.trim();

    if (state.isEmpty ||
        city.isEmpty ||
        area.isEmpty ||
        pincode.length != 6 ||
        int.tryParse(pincode) == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pincodeInvalidError)));
      return;
    }

    setState(() {
      _currentServiceLocation = ServiceLocation(
        state: state,
        city: city,
        area: area,
        pincode: pincode,
        source: 'search',
      );
      _selectedSavedAddressIndex = null;
    });
  }

  void _useGpsLocation() {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.gpsPermissionMessage)));
  }

  void _continue() {
    if (!_canContinue) {
      return;
    }
    final data = CustomerRegistrationData(
      fullName: _fullNameController.text.trim(),
      verifiedMobile: widget.verifiedMobile,
      verifiedEmail: widget.verifiedEmail,
      savedAddresses: List<CustomerAddress>.from(_savedAddresses),
      currentServiceLocation: _currentServiceLocation,
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RegistrationReviewScreen(data: data)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: warmOffWhite,
      appBar: AppBar(
        backgroundColor: warmOffWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ink),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.individualCustomerRegistrationTitle,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RegistrationSectionHeader(title: l10n.personalDetailsLabel),
                  const SizedBox(height: 14),
                  labeledRegistrationField(
                    label: l10n.fullNameLabel,
                    requiredMark: true,
                    field: TextField(
                      key: const Key('fullNameField'),
                      controller: _fullNameController,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 60,
                      onChanged: (_) => _validateFullName(),
                      decoration: registrationInputDecoration(
                        hint: l10n.fullNameHint,
                        errorText: _fullNameError,
                        hideCounter: true,
                      ),
                    ),
                  ),
                  if (widget.verifiedMobile != null) ...[
                    const SizedBox(height: 14),
                    labeledRegistrationField(
                      label: l10n.verifiedMobileLabel,
                      field: RegistrationVerifiedContactField(
                        icon: Icons.smartphone_outlined,
                        value: widget.verifiedMobile!,
                        l10n: l10n,
                      ),
                    ),
                  ],
                  if (widget.verifiedEmail != null) ...[
                    const SizedBox(height: 14),
                    labeledRegistrationField(
                      label: l10n.verifiedEmailLabel,
                      field: RegistrationVerifiedContactField(
                        icon: Icons.email_outlined,
                        value: widget.verifiedEmail!,
                        l10n: l10n,
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  RegistrationSectionHeader(
                    title: l10n.addressSectionTitle,
                    subtitle: l10n.addressSectionSubtitle,
                  ),
                  const SizedBox(height: 14),
                  PincodeLocationField(
                    key: _pinFieldKey,
                    pincodeLookup: widget.pincodeLookup,
                    initialSnapshot: _pinLookup,
                    postOfficeError: _postOfficeError,
                    onChanged: _onPinLookupChanged,
                  ),
                  if (_isPinLookupComplete) ...[
                    const SizedBox(height: 18),
                    labeledRegistrationField(
                      label: l10n.houseNumberLabel,
                      requiredMark: true,
                      field: TextField(
                        key: const Key('houseField'),
                        controller: _houseController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                        onChanged: (_) {
                          if (_houseError != null) {
                            setState(() => _houseError = null);
                          }
                        },
                        decoration: registrationInputDecoration(
                          errorText: _houseError,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    labeledRegistrationField(
                      label: l10n.buildingLabel,
                      optionalChip: l10n.optionalField,
                      field: TextField(
                        key: const Key('buildingField'),
                        controller: _buildingController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.text,
                        decoration: registrationInputDecoration(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    labeledRegistrationField(
                      label: l10n.streetLabel,
                      requiredMark: true,
                      field: TextField(
                        key: const Key('streetField'),
                        controller: _streetController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.streetAddress,
                        onChanged: (_) {
                          if (_streetError != null) {
                            setState(() => _streetError = null);
                          }
                        },
                        decoration: registrationInputDecoration(
                          errorText: _streetError,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    labeledRegistrationField(
                      label: l10n.landmarkLabel,
                      optionalChip: l10n.optionalField,
                      field: TextField(
                        key: const Key('landmarkField'),
                        controller: _landmarkController,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.text,
                        decoration: registrationInputDecoration(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    labeledRegistrationField(
                      label: l10n.addressLabel,
                      field: DropdownButtonFormField<String>(
                        initialValue: _addressLabel,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(
                            value: 'home',
                            child: Text(l10n.homeLabel),
                          ),
                          DropdownMenuItem(
                            value: 'office',
                            child: Text(l10n.officeLabel),
                          ),
                          DropdownMenuItem(
                            value: 'other',
                            child: Text(l10n.otherLabel),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _addressLabel = value);
                          }
                        },
                        decoration: registrationInputDecoration(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      value: _isDefaultAddress,
                      onChanged: (value) =>
                          setState(() => _isDefaultAddress = value ?? false),
                      title: Text(
                        l10n.defaultAddress,
                        style: const TextStyle(fontSize: 14, color: ink),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        key: const Key('saveAddressButton'),
                        onPressed: _saveAddress,
                        icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                        label: Text(l10n.saveAddress),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: brandRed,
                          side: const BorderSide(color: brandRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_savedAddresses.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    RegistrationSectionHeader(title: l10n.savedAddressSection),
                    const SizedBox(height: 10),
                    ..._savedAddresses.asMap().entries.map((entry) {
                      final index = entry.key;
                      final address = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SavedAddressCard(
                          address: address,
                          l10n: l10n,
                          onSetDefault: () => _setDefault(index),
                          onRemove: _savedAddresses.length > 1
                              ? () => _removeAddress(index)
                              : null,
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 26),
                  RegistrationSectionHeader(
                    title: l10n.currentServiceLocationSection,
                  ),
                  const SizedBox(height: 10),
                  if (_currentServiceLocation == null)
                    Text(
                      l10n.noServiceLocationSelected,
                      style: const TextStyle(color: muted, height: 1.4),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: fieldBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: brandRed),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _currentServiceLocation!.display,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: ink,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _currentServiceLocation = null),
                            child: Text(l10n.changeLocation),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _LocationOptionButton(
                        label: l10n.useCurrentGpsLocation,
                        icon: Icons.my_location,
                        onTap: _useGpsLocation,
                      ),
                      _LocationOptionButton(
                        label: l10n.chooseSavedAddress,
                        icon: Icons.home_outlined,
                        onTap: () {
                          if (_savedAddresses.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.atLeastOneAddress)),
                            );
                            return;
                          }
                          setState(() => _locationMode = 1);
                        },
                      ),
                      _LocationOptionButton(
                        label: l10n.searchAnotherLocation,
                        icon: Icons.search,
                        onTap: () => setState(() => _locationMode = 2),
                      ),
                    ],
                  ),
                  if (_locationMode == 1 && _savedAddresses.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedSavedAddressIndex,
                      isExpanded: true,
                      decoration: registrationInputDecoration(),
                      items: _savedAddresses
                          .asMap()
                          .entries
                          .map(
                            (entry) => DropdownMenuItem<int>(
                              key: Key('savedAddressOption_${entry.key}'),
                              value: entry.key,
                              child: Text(
                                entry.value.display,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (index) {
                        if (index != null) {
                          _useSavedAddressAsServiceLocation(index);
                        }
                      },
                    ),
                  ],
                  if (_locationMode == 2) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _serviceStateController,
                      decoration: registrationInputDecoration(
                        hint: l10n.stateLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _serviceCityController,
                      decoration: registrationInputDecoration(
                        hint: l10n.cityLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _serviceAreaController,
                      decoration: registrationInputDecoration(
                        hint: l10n.areaLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _servicePincodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: registrationInputDecoration(
                        hint: l10n.pincodeLabel,
                        hideCounter: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _useSearchedServiceLocation,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: brandRed,
                          side: const BorderSide(color: brandRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(l10n.searchAnotherLocation),
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      key: const Key('reviewButton'),
                      onPressed: _canContinue ? _continue : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandRed,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: brandRed.withValues(
                          alpha: 0.38,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(l10n.reviewRegistration),
                    ),
                  ),
                  if (_savedAddresses.isEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.atLeastOneAddress,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: brandRed, fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedAddressCard extends StatelessWidget {
  const _SavedAddressCard({
    required this.address,
    required this.l10n,
    required this.onSetDefault,
    this.onRemove,
  });

  final CustomerAddress address;
  final AppLocalizations l10n;
  final VoidCallback onSetDefault;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final streetLine = address.streetLine;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                addressLabelFor(address.label, l10n),
                style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
              ),
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: brandRed.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.defaultAddress,
                    style: const TextStyle(
                      fontSize: 12,
                      color: brandRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.close, size: 18),
                ),
            ],
          ),
          if (streetLine.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(streetLine, style: const TextStyle(color: ink, height: 1.35)),
          ],
          const SizedBox(height: 4),
          Text(
            address.display,
            style: const TextStyle(color: muted, height: 1.35),
          ),
          if (!address.isDefault)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onSetDefault,
                child: Text(l10n.defaultAddress),
              ),
            ),
        ],
      ),
    );
  }
}

class _LocationOptionButton extends StatelessWidget {
  const _LocationOptionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class RegistrationReviewScreen extends StatefulWidget {
  const RegistrationReviewScreen({super.key, required this.data});

  final CustomerRegistrationData data;
  @override
  State<RegistrationReviewScreen> createState() => _RegistrationReviewState();
}

class _RegistrationReviewState extends State<RegistrationReviewScreen> {
  bool saving = false;
  CustomerRegistrationData get data => widget.data;

  CustomerAddress get _primaryAddress {
    for (final address in data.savedAddresses) {
      if (address.isDefault) {
        return address;
      }
    }
    return data.savedAddresses.first;
  }

  bool get _canContinue {
    if (data.fullName.trim().length < 2 || data.savedAddresses.isEmpty) {
      return false;
    }
    final address = _primaryAddress;
    return address.pincode.length == 6 &&
        address.area.trim().isNotEmpty &&
        address.house.trim().isNotEmpty &&
        address.street.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final address = _primaryAddress;
    final extraAddresses = data.savedAddresses
        .where((item) => !identical(item, address))
        .toList();

    return Scaffold(
      backgroundColor: warmOffWhite,
      appBar: AppBar(
        backgroundColor: warmOffWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ink),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.temporaryReviewTitle,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.temporaryReviewMessage,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RegistrationReviewCard(
                    title: l10n.personalDetailsLabel,
                    children: [
                      RegistrationReviewRow(
                        label: l10n.fullNameLabel,
                        value: data.fullName,
                      ),
                      if (data.verifiedMobile != null)
                        RegistrationReviewRow(
                          label: l10n.verifiedMobileLabel,
                          value: data.verifiedMobile!,
                        ),
                      if (data.verifiedEmail != null)
                        RegistrationReviewRow(
                          label: l10n.verifiedEmailLabel,
                          value: data.verifiedEmail!,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  RegistrationReviewCard(
                    title: l10n.addressSectionTitle,
                    children: [
                      RegistrationReviewRow(
                        label: l10n.pincodeInputLabel,
                        value: address.pincode,
                      ),
                      RegistrationReviewRow(
                        label: l10n.postOfficeLabel,
                        value: address.area,
                      ),
                      RegistrationReviewRow(
                        label: l10n.districtLabel,
                        value: address.city,
                      ),
                      RegistrationReviewRow(
                        label: l10n.stateLabel,
                        value: address.state,
                      ),
                      RegistrationReviewRow(
                        label: l10n.houseNumberLabel,
                        value: address.house,
                      ),
                      RegistrationReviewRow(
                        label: l10n.buildingLabel,
                        value: address.building,
                      ),
                      RegistrationReviewRow(
                        label: l10n.streetLabel,
                        value: address.street,
                      ),
                      RegistrationReviewRow(
                        label: l10n.landmarkLabel,
                        value: address.landmark,
                      ),
                      if (extraAddresses.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        const Divider(color: fieldBorder),
                        const SizedBox(height: 6),
                        ...extraAddresses.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '${addressLabelFor(item.label, l10n)}: '
                              '${[item.streetLine, item.display].where((part) => part.trim().isNotEmpty).join(', ')}',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 13.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  RegistrationReviewCard(
                    title: l10n.currentServiceLocationSection,
                    children: [
                      Text(
                        data.currentServiceLocation?.display ??
                            l10n.noServiceLocationSelected,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      key: const Key('editReviewButton'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: brandRed,
                        side: const BorderSide(color: brandRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(l10n.editRegistration),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      key: const Key('reviewContinueButton'),
                      onPressed: _canContinue && !saving
                          ? () async {
                              setState(() => saving = true);
                              try {
                                final a = await DemoSessionStore.registerBuyer(
                                  data,
                                );
                                if (context.mounted) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          IndividualCustomerDashboard(
                                            account: a,
                                            serviceLocation: data
                                                .currentServiceLocation
                                                ?.display,
                                          ),
                                    ),
                                    (_) => false,
                                  );
                                }
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        Localizations.localeOf(context)
                                                    .languageCode ==
                                                'hi'
                                            ? 'डेमो खाता नहीं बना। सत्यापित पहचान जाँचें या लॉग इन करें।'
                                            : 'Could not create the demo account. Check your verified identity or sign in.',
                                      ),
                                    ),
                                  );
                                }
                              } finally {
                                if (mounted) setState(() => saving = false);
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandRed,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: brandRed.withValues(
                          alpha: 0.38,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(l10n.continueButton),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
