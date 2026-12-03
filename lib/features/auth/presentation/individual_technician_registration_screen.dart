import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sabsudhrega_frontend/features/auth/data/technician_registration_draft_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/technician_registration_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/technician_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/pincode_location_field.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/registration_form_widgets.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/individual_technician_dashboard.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

/// Complete Individual Technician registration flow.
///
/// Seven steps: personal details, services, work location, KYC, profile
/// photo, review and success. All state lives in this screen so values are
/// preserved while moving back and forth, and the whole form can be saved
/// ("Continue Later") through [TechnicianRegistrationDraftStore].
///
/// Submission uses the local repository until the real verification process
/// exists; KYC remains `pending` and the created local session is available.
class IndividualTechnicianRegistrationScreen extends StatefulWidget {
  const IndividualTechnicianRegistrationScreen({
    super.key,
    this.verifiedMobile,
    this.verifiedEmail,
    this.pincodeLookup,
    this.serviceCatalog,
    this.mediaPicker,
    this.draftStore,
    this.registrationRepository,
  });

  final String? verifiedMobile;
  final String? verifiedEmail;

  /// Injectable PIN code lookup service (India Post API when null).
  final PincodeLookupRepository? pincodeLookup;

  /// Injectable service catalogue (local demo list when null).
  final ServiceCatalogRepository? serviceCatalog;

  /// Injectable photo/document picker (device plugins when null).
  final RegistrationMediaPicker? mediaPicker;

  /// Injectable draft store (SharedPreferences when null).
  final TechnicianRegistrationDraftStore? draftStore;

  final TechnicianRegistrationRepository? registrationRepository;

  @override
  State<IndividualTechnicianRegistrationScreen> createState() =>
      _IndividualTechnicianRegistrationScreenState();
}

enum _SourceOption { camera, gallery, file }

class _IndividualTechnicianRegistrationScreenState
    extends State<IndividualTechnicianRegistrationScreen> {
  static const int _personalStep = 0;
  static const int _servicesStep = 1;
  static const int _workLocationStep = 2;
  static const int _kycStep = 3;
  static const int _photoStep = 4;
  static const int _reviewStep = 5;
  static const int _successStep = 6;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _serviceSearchController =
      TextEditingController();
  final TextEditingController _houseController = TextEditingController();
  final TextEditingController _buildingController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();
  final TextEditingController _legalNameController = TextEditingController();
  final TextEditingController _aadhaarController = TextEditingController();
  final TextEditingController _panController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final GlobalKey<PincodeLocationFieldState> _pinFieldKey =
      GlobalKey<PincodeLocationFieldState>();
  final GlobalKey<PincodeLocationFieldState> _coveragePinFieldKey =
      GlobalKey<PincodeLocationFieldState>();

  late final ServiceCatalogRepository _catalogRepository;
  late final RegistrationMediaPicker _mediaPicker;
  late final TechnicianRegistrationDraftStore _draftStore;
  late final TechnicianRegistrationRepository _registrationRepository;
  late final bool _ownsCatalog;
  late final bool _ownsMediaPicker;

  int _step = _personalStep;

  // Step 1 — personal details.
  String? _fullNameError;

  // Step 2 — services.
  List<ServiceCategory> _catalog = const <ServiceCategory>[];
  bool _catalogLoading = true;
  bool _catalogError = false;
  bool _submitting = false;
  String? _servicesError;
  String? _expandedCategoryId;
  final Set<String> _selectedCategoryIds = <String>{};
  final Set<String> _selectedSubcategoryIds = <String>{};

  // Step 3 — work location.
  PincodeLookupSnapshot _pinLookup = const PincodeLookupSnapshot();
  String? _resolvedLookupPin;
  String? _houseError;
  String? _streetError;
  String? _postOfficeError;
  final List<ServiceLocation> _coverageLocations = <ServiceLocation>[];
  String? _coverageError;
  bool _showCoverageForm = false;
  PincodeLookupSnapshot _coveragePinLookup = const PincodeLookupSnapshot();
  String? _coveragePostOfficeError;

  // Step 4 — KYC.
  String? _legalNameError;
  String? _aadhaarError;
  String? _panError;
  TechnicianKycDocument? _identityProof;
  TechnicianKycDocument? _addressProof;
  String? _identityProofError;
  String? _addressProofError;
  final KycStatus _kycStatus = KycStatus.pending;

  // Step 5 — profile photo.
  PickedMedia? _profilePhoto;
  String? _photoError;
  DemoAccount? _submittedAccount;

  @override
  void initState() {
    super.initState();
    _ownsCatalog = widget.serviceCatalog == null;
    _catalogRepository =
        widget.serviceCatalog ?? const LocalDemoServiceCatalogRepository();
    _ownsMediaPicker = widget.mediaPicker == null;
    _mediaPicker = widget.mediaPicker ?? DeviceRegistrationMediaPicker();
    _draftStore = widget.draftStore ?? const TechnicianRegistrationDraftStore();
    _registrationRepository =
        widget.registrationRepository ??
        const TechnicianRegistrationRepository();
    _loadCatalog();
    _restoreDraft();
  }

  @override
  void dispose() {
    if (_ownsCatalog) {
      _catalogRepository.close();
    }
    if (_ownsMediaPicker) {
      _mediaPicker.close();
    }
    _fullNameController.dispose();
    _serviceSearchController.dispose();
    _houseController.dispose();
    _buildingController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _legalNameController.dispose();
    _aadhaarController.dispose();
    _panController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  // ---------------------------------------------------------------------
  // Catalogue and draft lifecycle
  // ---------------------------------------------------------------------

  Future<void> _loadCatalog() async {
    try {
      final categories = await _catalogRepository.loadCategories();
      if (!mounted) {
        return;
      }
      setState(() {
        _catalog = categories;
        _catalogLoading = false;
        _catalogError = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _catalogLoading = false;
        _catalogError = true;
      });
    }
  }

  Future<void> _saveDraft() async {
    if (_step >= _successStep) {
      return;
    }
    await _draftStore.save(_currentData());
  }

  Future<void> _restoreDraft() async {
    final draft = await _draftStore.load();
    if (draft == null || !mounted) {
      return;
    }
    final data = draft.data;
    setState(() {
      if (data.fullName.trim().isNotEmpty) {
        _fullNameController.text = data.fullName.trim();
      }
      _selectedCategoryIds.addAll(data.serviceCategoryIds);
      _selectedSubcategoryIds.addAll(data.serviceSubcategoryIds);

      final address = data.workAddress;
      if (address != null && address.pincode.length == 6) {
        _pinLookup = PincodeLookupSnapshot(
          pin: address.pincode,
          isComplete: true,
          state: address.state,
          district: address.city,
          area: address.area,
        );
        _resolvedLookupPin = address.pincode;
        _houseController.text = address.house;
        _buildingController.text = address.building;
        _streetController.text = address.street;
        _landmarkController.text = address.landmark;
      }
      _coverageLocations.addAll(data.coverageLocations);
      if (data.kyc.legalName.trim().isNotEmpty) {
        _legalNameController.text = data.kyc.legalName.trim();
      }
      if (data.kyc.aadhaarNumber.trim().isNotEmpty) {
        _aadhaarController.text = data.kyc.aadhaarNumber.trim();
      }
      if (data.kyc.panNumber.trim().isNotEmpty) {
        _panController.text = data.kyc.panNumber.trim();
      }
    });

    // The PIN field is only mounted once the work-location step opens, so
    // adopt the restored snapshot here when it already exists.
    _pinFieldKey.currentState?.adopt(_pinLookup);

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.draftRestoredMessage)));
    }
  }

  TechnicianRegistrationData _currentData() {
    return TechnicianRegistrationData(
      fullName: _fullNameController.text.trim(),
      verifiedMobile: widget.verifiedMobile,
      verifiedEmail: widget.verifiedEmail,
      serviceCategoryIds: List<String>.from(_selectedCategoryIds),
      serviceSubcategoryIds: List<String>.from(_selectedSubcategoryIds),
      workAddress: _buildWorkAddress(),
      coverageLocations: List<ServiceLocation>.from(_coverageLocations),
      kyc: TechnicianKycDetails(
        legalName: _legalNameController.text.trim(),
        aadhaarNumber: _aadhaarController.text.trim(),
        panNumber: _panController.text.trim().toUpperCase(),
        identityProof: _identityProof,
        addressProof: _addressProof,
        status: _kycStatus,
      ),
      profilePhoto: _profilePhoto,
    );
  }

  CustomerAddress? _buildWorkAddress() {
    final snapshot = _pinLookup;
    if (!snapshot.isComplete) {
      return null;
    }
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
    return CustomerAddress(
      label: 'home',
      state: snapshot.state,
      city: snapshot.district,
      area: snapshot.area,
      pincode: snapshot.pin,
      house: house,
      building: building,
      street: street,
      landmark: landmark,
      fullAddress: streetLine,
      isDefault: true,
    );
  }

  // ---------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------

  void _goToStep(int step) {
    _saveDraft();
    setState(() => _step = step);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  void _onBack() {
    if (_step == 0 || _step == _successStep) {
      Navigator.of(context).maybePop();
      return;
    }
    _saveDraft();
    setState(() => _step -= 1);
  }

  void _onContinue() {
    if (_step == _reviewStep) {
      _submit();
      return;
    }
    if (!_validateStep(_step)) {
      return;
    }
    if (_step == _workLocationStep) {
      _prefillLegalName();
    }
    _goToStep(_step + 1);
  }

  Future<void> _continueLater() async {
    await _saveDraft();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_l10n.draftSavedMessage)));
    Navigator.of(context).maybePop();
  }

  void _prefillLegalName() {
    if (_legalNameController.text.trim().isEmpty) {
      final name = _fullNameController.text.trim();
      if (name.isNotEmpty) {
        _legalNameController.text = name;
      }
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final invalidStep = _firstInvalidStep();
    if (invalidStep != null) {
      setState(() => _step = invalidStep);
      _validateStep(invalidStep);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_l10n.completeAllSectionsMessage)));
      return;
    }
    setState(() => _submitting = true);
    try {
      final record = await _registrationRepository.submit(_currentData());
      _submittedAccount = await DemoSessionStore.load();
      if (_submittedAccount?.id != record.accountId) {
        throw StateError('Local technician account was not created');
      }
      await _draftStore.clear();
      if (mounted) setState(() => _step = _successStep);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit registration: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  // ---------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------

  bool _validateStep(int step) {
    switch (step) {
      case _personalStep:
        return _validatePersonal();
      case _servicesStep:
        return _validateServices();
      case _workLocationStep:
        return _validateWorkLocation();
      case _kycStep:
        return _validateKyc();
      case _photoStep:
        return _validatePhoto();
      default:
        return true;
    }
  }

  bool _validatePersonal() {
    final text = _fullNameController.text.trim();
    setState(() {
      if (text.isEmpty) {
        _fullNameError = _l10n.fullNameRequired;
      } else if (text.length < 2) {
        _fullNameError = _l10n.fullNameInvalidError;
      } else {
        _fullNameError = null;
      }
    });
    return _fullNameError == null;
  }

  bool _validateServices() {
    setState(() {
      _servicesError =
          (_selectedCategoryIds.isEmpty || _selectedSubcategoryIds.isEmpty)
          ? _l10n.servicesRequiredError
          : null;
    });
    return _servicesError == null;
  }

  bool _validateWorkLocation() {
    if (_pinLookup.isLookingUp) {
      return false;
    }
    final pinValid = _pinFieldKey.currentState?.validate() ?? false;
    final snapshot = _pinLookup;
    setState(() {
      if (pinValid && snapshot.hasMultiplePostOffices) {
        _postOfficeError = snapshot.selectedPostOfficeIndex == null
            ? _l10n.postOfficeRequiredError
            : null;
      } else {
        _postOfficeError = null;
      }
      _houseError = _houseController.text.trim().isEmpty
          ? _l10n.houseNumberRequiredError
          : null;
      _streetError = _streetController.text.trim().isEmpty
          ? _l10n.streetRequiredError
          : null;
      _coverageError = _coverageLocations.isEmpty
          ? _l10n.coverageRequiredError
          : null;
    });
    return pinValid &&
        _postOfficeError == null &&
        _houseError == null &&
        _streetError == null &&
        _coverageError == null;
  }

  bool _validateKyc() {
    final legalName = _legalNameController.text.trim();
    final aadhaar = _aadhaarController.text.trim();
    final pan = _panController.text.trim().toUpperCase();
    setState(() {
      if (legalName.isEmpty) {
        _legalNameError = _l10n.fullNameRequired;
      } else if (legalName.length < 2) {
        _legalNameError = _l10n.fullNameInvalidError;
      } else {
        _legalNameError = null;
      }
      _aadhaarError = RegExp(r'^[0-9]{12}$').hasMatch(aadhaar)
          ? null
          : _l10n.aadhaarInvalidError;
      if (pan.isEmpty) {
        _panError = null;
      } else {
        _panError = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(pan)
            ? null
            : _l10n.panInvalidError;
      }
      _identityProofError = _identityProof == null
          ? _l10n.identityProofRequired
          : null;
      _addressProofError = _addressProof == null
          ? _l10n.addressProofRequired
          : null;
    });
    return _legalNameError == null &&
        _aadhaarError == null &&
        _panError == null &&
        _identityProofError == null &&
        _addressProofError == null;
  }

  bool _validatePhoto() {
    setState(() {
      _photoError = _profilePhoto == null ? _l10n.profilePhotoRequired : null;
    });
    return _photoError == null;
  }

  /// Pure check (no side effects) used by the review step to decide whether
  /// submission may continue.
  int? _firstInvalidStep() {
    if (_fullNameController.text.trim().length < 2) {
      return _personalStep;
    }
    if (_selectedCategoryIds.isEmpty || _selectedSubcategoryIds.isEmpty) {
      return _servicesStep;
    }
    if (!_isWorkLocationValid) {
      return _workLocationStep;
    }
    if (!_isKycValid) {
      return _kycStep;
    }
    if (_profilePhoto == null) {
      return _photoStep;
    }
    return null;
  }

  bool get _isWorkLocationValid {
    if (_pinLookup.isLookingUp || !_pinLookup.isComplete) {
      return false;
    }
    if (_pinLookup.hasMultiplePostOffices &&
        _pinLookup.selectedPostOfficeIndex == null) {
      return false;
    }
    if (_houseController.text.trim().isEmpty ||
        _streetController.text.trim().isEmpty) {
      return false;
    }
    return _coverageLocations.isNotEmpty;
  }

  bool get _isKycValid {
    if (_legalNameController.text.trim().length < 2) {
      return false;
    }
    if (!RegExp(r'^[0-9]{12}$').hasMatch(_aadhaarController.text.trim())) {
      return false;
    }
    final pan = _panController.text.trim().toUpperCase();
    if (pan.isNotEmpty && !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(pan)) {
      return false;
    }
    return _identityProof != null && _addressProof != null;
  }

  // ---------------------------------------------------------------------
  // Step 1 — personal details
  // ---------------------------------------------------------------------

  void _onFullNameChanged(String value) {
    if (_fullNameError != null) {
      setState(() => _fullNameError = null);
    }
  }

  // ---------------------------------------------------------------------
  // Step 2 — services
  // ---------------------------------------------------------------------

  List<ServiceCategory> get _filteredCategories {
    final query = _serviceSearchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _catalog;
    }
    return _catalog.where((category) {
      if (category.name.toLowerCase().contains(query)) {
        return true;
      }
      final nameHi = category.nameHi?.toLowerCase() ?? '';
      if (nameHi.contains(query)) {
        return true;
      }
      return category.subcategories.any(
        (subcategory) =>
            subcategory.name.toLowerCase().contains(query) ||
            (subcategory.nameHi?.toLowerCase() ?? '').contains(query),
      );
    }).toList();
  }

  ServiceCategory? _categoryById(String id) {
    for (final category in _catalog) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  String _categoryName(String id, AppLocalizations l10n) {
    final category = _categoryById(id);
    if (category == null) {
      return id;
    }
    return category.localized(Localizations.localeOf(context).languageCode);
  }

  String _subcategoryName(ServiceSubcategory subcategory) {
    return subcategory.localized(Localizations.localeOf(context).languageCode);
  }

  void _toggleCategory(ServiceCategory category) {
    setState(() {
      if (_selectedCategoryIds.contains(category.id)) {
        _selectedCategoryIds.remove(category.id);
        _selectedSubcategoryIds.removeWhere(
          (id) => category.subcategories.any((item) => item.id == id),
        );
      } else {
        _selectedCategoryIds.add(category.id);
      }
      _servicesError = null;
    });
  }

  void _toggleSubcategory(
    ServiceCategory category,
    ServiceSubcategory subcategory,
  ) {
    setState(() {
      if (_selectedSubcategoryIds.contains(subcategory.id)) {
        _selectedSubcategoryIds.remove(subcategory.id);
      } else {
        _selectedSubcategoryIds.add(subcategory.id);
        _selectedCategoryIds.add(category.id);
      }
      _servicesError = null;
    });
  }

  void _removeCategorySelection(String categoryId) {
    final category = _categoryById(categoryId);
    if (category == null) {
      setState(() => _selectedCategoryIds.remove(categoryId));
      return;
    }
    _toggleCategory(category);
  }

  void _removeSubcategorySelection(String categoryId, String subcategoryId) {
    final category = _categoryById(categoryId);
    final subcategory = category?.subcategoryById(subcategoryId);
    if (category == null || subcategory == null) {
      setState(() => _selectedSubcategoryIds.remove(subcategoryId));
      return;
    }
    _toggleSubcategory(category, subcategory);
  }

  // ---------------------------------------------------------------------
  // Step 3 — work location and coverage areas
  // ---------------------------------------------------------------------

  void _onWorkPinChanged(PincodeLookupSnapshot snapshot) {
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

  void _useGpsLocation() {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_l10n.gpsPermissionMessage)));
  }

  void _onCoveragePinChanged(PincodeLookupSnapshot snapshot) {
    setState(() {
      _coveragePinLookup = snapshot;
      if (snapshot.selectedPostOfficeIndex != null) {
        _coveragePostOfficeError = null;
      }
    });
  }

  bool _coverageAlreadyExists(PincodeLookupSnapshot snapshot) {
    return _coverageLocations.any(
      (location) =>
          location.pincode == snapshot.pin &&
          location.area.toLowerCase() == snapshot.area.toLowerCase(),
    );
  }

  void _addCoverageArea() {
    final valid = _coveragePinFieldKey.currentState?.validate() ?? false;
    final snapshot = _coveragePinLookup;
    final needsPostOffice =
        valid &&
        snapshot.hasMultiplePostOffices &&
        snapshot.selectedPostOfficeIndex == null;

    setState(() {
      _coveragePostOfficeError = needsPostOffice
          ? _l10n.postOfficeRequiredError
          : null;
    });
    if (!valid || needsPostOffice) {
      return;
    }
    if (_coverageAlreadyExists(snapshot)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.coverageAlreadyAdded)));
      return;
    }
    setState(() {
      _coverageLocations.add(
        ServiceLocation(
          state: snapshot.state,
          city: snapshot.district,
          area: snapshot.area,
          pincode: snapshot.pin,
          source: 'manual',
        ),
      );
      _coverageError = null;
      _showCoverageForm = false;
      _coveragePostOfficeError = null;
    });
    _coveragePinFieldKey.currentState?.clear();
  }

  void _addWorkLocationAsCoverage() {
    final snapshot = _pinLookup;
    if (!snapshot.isComplete) {
      return;
    }
    if (_coverageAlreadyExists(snapshot)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.coverageAlreadyAdded)));
      return;
    }
    setState(() {
      _coverageLocations.add(
        ServiceLocation(
          state: snapshot.state,
          city: snapshot.district,
          area: snapshot.area,
          pincode: snapshot.pin,
          source: 'work',
        ),
      );
      _coverageError = null;
    });
  }

  void _removeCoverageArea(int index) {
    setState(() {
      _coverageLocations.removeAt(index);
      if (_coverageLocations.isEmpty) {
        _coverageError = _l10n.coverageRequiredError;
      }
    });
  }

  // ---------------------------------------------------------------------
  // Step 4 — KYC documents
  // ---------------------------------------------------------------------

  Future<_SourceOption?> _showSourceSheet({
    required String title,
    bool includeFile = false,
  }) {
    return showModalBottomSheet<_SourceOption>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined, color: ink),
                title: Text(_l10n.cameraOption),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_SourceOption.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: ink),
                title: Text(_l10n.galleryOption),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_SourceOption.gallery),
              ),
              if (includeFile)
                ListTile(
                  leading: const Icon(Icons.folder_open_outlined, color: ink),
                  title: Text(_l10n.fileOption),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_SourceOption.file),
                ),
              ListTile(
                title: Text(
                  _l10n.cancelOption,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted),
                ),
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  PhotoSource? _photoSourceOf(_SourceOption option) {
    switch (option) {
      case _SourceOption.camera:
        return PhotoSource.camera;
      case _SourceOption.gallery:
        return PhotoSource.gallery;
      case _SourceOption.file:
        return null;
    }
  }

  Future<void> _pickProfilePhoto() async {
    final option = await _showSourceSheet(title: _l10n.choosePhotoSource);
    if (option == null || !mounted) {
      return;
    }
    final source = _photoSourceOf(option);
    if (source == null) {
      return;
    }
    final media = await _mediaPicker.pickPhoto(source: source);
    if (media == null || !mounted) {
      return;
    }
    setState(() {
      _profilePhoto = media;
      _photoError = null;
    });
  }

  void _removeProfilePhoto() {
    setState(() {
      _profilePhoto = null;
    });
  }

  Future<void> _pickIdentityProof() async {
    final option = await _showSourceSheet(
      title: _l10n.chooseDocumentSource,
      includeFile: true,
    );
    if (option == null || !mounted) {
      return;
    }
    final media = option == _SourceOption.file
        ? await _mediaPicker.pickDocument()
        : await _mediaPicker.pickPhoto(source: _photoSourceOf(option)!);
    if (media == null || !mounted) {
      return;
    }
    setState(() {
      _identityProof = TechnicianKycDocument(
        type: KycDocumentType.identityProof,
        media: media,
      );
      _identityProofError = null;
    });
  }

  Future<void> _pickAddressProof() async {
    final option = await _showSourceSheet(
      title: _l10n.chooseDocumentSource,
      includeFile: true,
    );
    if (option == null || !mounted) {
      return;
    }
    final media = option == _SourceOption.file
        ? await _mediaPicker.pickDocument()
        : await _mediaPicker.pickPhoto(source: _photoSourceOf(option)!);
    if (media == null || !mounted) {
      return;
    }
    setState(() {
      _addressProof = TechnicianKycDocument(
        type: KycDocumentType.addressProof,
        media: media,
      );
      _addressProofError = null;
    });
  }

  void _removeIdentityProof() {
    setState(() => _identityProof = null);
  }

  void _removeAddressProof() {
    setState(() => _addressProof = null);
  }

  // ---------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    final showChrome = _step < _successStep;

    return Scaffold(
      backgroundColor: warmOffWhite,
      appBar: AppBar(
        backgroundColor: warmOffWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ink),
          onPressed: _onBack,
        ),
        title: Text(
          l10n.individualTechnicianRegistrationTitle,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (showChrome)
            if (MediaQuery.sizeOf(context).width < 400)
              IconButton(
                key: const Key('continueLaterButton'),
                tooltip: l10n.continueLater,
                onPressed: _continueLater,
                icon: const Icon(Icons.bookmark_add_outlined),
              )
            else
              TextButton(
                key: const Key('continueLaterButton'),
                onPressed: _continueLater,
                child: Text(
                  l10n.continueLater,
                  style: const TextStyle(
                    color: brandRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (showChrome) _buildProgressHeader(l10n),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _buildCurrentStep(l10n),
                  ),
                ),
              ),
            ),
            if (showChrome) _buildBottomBar(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep(AppLocalizations l10n) {
    switch (_step) {
      case _personalStep:
        return _buildPersonalStep(l10n);
      case _servicesStep:
        return _buildServicesStep(l10n);
      case _workLocationStep:
        return _buildWorkLocationStep(l10n);
      case _kycStep:
        return _buildKycStep(l10n);
      case _photoStep:
        return _buildPhotoStep(l10n);
      case _reviewStep:
        return _buildReviewStep(l10n);
      default:
        return _buildSuccessStep(l10n);
    }
  }

  String _stepTitle(AppLocalizations l10n) {
    switch (_step) {
      case _personalStep:
        return l10n.personalDetailsLabel;
      case _servicesStep:
        return l10n.selectServicesTitle;
      case _workLocationStep:
        return l10n.workLocationTitle;
      case _kycStep:
        return l10n.kycVerificationTitle;
      case _photoStep:
        return l10n.profilePhotoTitle;
      default:
        return l10n.reviewRegistrationTitle;
    }
  }

  Widget _buildProgressHeader(AppLocalizations l10n) {
    return Container(
      color: warmOffWhite,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (int index = 0; index <= _reviewStep; index++) ...[
                    _StepDot(
                      number: index + 1,
                      state: index < _step
                          ? _StepDotState.done
                          : index == _step
                          ? _StepDotState.current
                          : _StepDotState.todo,
                    ),
                    if (index != _reviewStep)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index < _step ? brandRed : fieldBorder,
                        ),
                      ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _stepTitle(l10n),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ink,
                        height: 1.25,
                      ),
                    ),
                  ),
                  Text(
                    l10n.stepProgress(_step + 1, _reviewStep + 1),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_step + 1) / (_reviewStep + 1),
                  minHeight: 6,
                  color: brandRed,
                  backgroundColor: chipBackground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(AppLocalizations l10n) {
    final isReview = _step == _reviewStep;
    return Container(
      color: warmOffWhite,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Row(
            children: [
              if (_step > 0) ...[
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      key: const Key('backButton'),
                      onPressed: _onBack,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ink,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(l10n.backButton),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    key: Key(
                      isReview ? 'submitRegistrationButton' : 'continueButton',
                    ),
                    onPressed: _onContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      isReview ? l10n.submitRegistration : l10n.continueButton,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Step builders
  // ---------------------------------------------------------------------

  Widget _buildPersonalStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.personalDetailsLabel,
          subtitle: l10n.personalDetailsSubtitle,
        ),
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
            onChanged: _onFullNameChanged,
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
          title: l10n.profilePhotoTitle,
          subtitle: l10n.profilePhotoStepSubtitle,
        ),
        const SizedBox(height: 14),
        _buildPhotoSection(l10n, compact: true),
      ],
    );
  }

  Widget _buildServicesStep(AppLocalizations l10n) {
    final filtered = _filteredCategories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.selectServicesTitle,
          subtitle: l10n.selectServicesSubtitle,
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('serviceSearchField'),
          controller: _serviceSearchController,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: registrationInputDecoration(
            hint: l10n.searchServicesHint,
            suffixIcon: _serviceSearchController.text.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.search, color: muted, size: 20),
                  )
                : IconButton(
                    key: const Key('clearServiceSearchButton'),
                    icon: const Icon(Icons.close, color: muted, size: 18),
                    onPressed: () {
                      setState(() => _serviceSearchController.clear());
                    },
                  ),
          ),
        ),
        const SizedBox(height: 16),
        if (_catalogLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: brandRed),
            ),
          )
        else if (_catalogError) ...[
          Text(
            l10n.catalogLoadError,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () {
                setState(() => _catalogLoading = true);
                _loadCatalog();
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.retryButton),
              style: TextButton.styleFrom(foregroundColor: brandRed),
            ),
          ),
        ] else if (filtered.isEmpty)
          Text(
            l10n.noServicesFound,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, height: 1.4),
          )
        else
          ...filtered.map((category) => _buildCategoryCard(category, l10n)),
        if (_servicesError != null) ...[
          const SizedBox(height: 4),
          Text(
            _servicesError!,
            style: const TextStyle(color: brandRed, fontSize: 13, height: 1.35),
          ),
        ],
        if (_selectedCategoryIds.isNotEmpty ||
            _selectedSubcategoryIds.isNotEmpty) ...[
          const SizedBox(height: 24),
          RegistrationSectionHeader(title: l10n.selectedServicesLabel),
          const SizedBox(height: 10),
          if (_selectedCategoryIds.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in _selectedCategoryIds)
                  _SelectionChip(
                    key: Key('selectedCategory_$id'),
                    label: _categoryName(id, l10n),
                    onRemove: () => _removeCategorySelection(id),
                  ),
              ],
            ),
          ],
          if (_selectedSubcategoryIds.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in _selectedSubcategoryIds)
                  _SelectionChip(
                    key: Key('selectedSubcategory_$id'),
                    label: _subcategoryNameById(id),
                    onRemove: () {
                      final owner = _ownerCategoryOf(id);
                      if (owner == null) {
                        setState(() => _selectedSubcategoryIds.remove(id));
                      } else {
                        _removeSubcategorySelection(owner.id, id);
                      }
                    },
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }

  String _subcategoryNameById(String id) {
    for (final category in _catalog) {
      final subcategory = category.subcategoryById(id);
      if (subcategory != null) {
        return _subcategoryName(subcategory);
      }
    }
    return id;
  }

  ServiceCategory? _ownerCategoryOf(String subcategoryId) {
    for (final category in _catalog) {
      if (category.subcategoryById(subcategoryId) != null) {
        return category;
      }
    }
    return null;
  }

  Widget _buildCategoryCard(ServiceCategory category, AppLocalizations l10n) {
    final isExpanded = _expandedCategoryId == category.id;
    final isCategorySelected = _selectedCategoryIds.contains(category.id);
    final selectedCount = category.subcategories
        .where((item) => _selectedSubcategoryIds.contains(item.id))
        .length;
    final localeCode = Localizations.localeOf(context).languageCode;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCategorySelected ? brandRed : fieldBorder,
          width: isCategorySelected ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              setState(() {
                _expandedCategoryId = isExpanded ? null : category.id;
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
              child: Row(
                children: [
                  Checkbox(
                    key: Key('categoryCheckbox_${category.id}'),
                    value: isCategorySelected,
                    activeColor: brandRed,
                    checkColor: Colors.white,
                    onChanged: (_) => _toggleCategory(category),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.localized(localeCode),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ink,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedCount > 0
                              ? '${l10n.selectedCountLabel(selectedCount)} · '
                                    '${l10n.subcategoryCountLabel(category.subcategories.length)}'
                              : l10n.subcategoryCountLabel(
                                  category.subcategories.length,
                                ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: muted,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: muted,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.chooseSubcategoriesHint,
                    style: const TextStyle(fontSize: 12.5, color: muted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final subcategory in category.subcategories)
                        _SubcategoryChip(
                          key: Key('subcategory_${subcategory.id}'),
                          label: subcategory.localized(localeCode),
                          selected: _selectedSubcategoryIds.contains(
                            subcategory.id,
                          ),
                          onTap: () =>
                              _toggleSubcategory(category, subcategory),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWorkLocationStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.workLocationTitle,
          subtitle: l10n.workLocationSubtitle,
        ),
        const SizedBox(height: 14),
        PincodeLocationField(
          key: _pinFieldKey,
          pincodeLookup: widget.pincodeLookup,
          initialSnapshot: _pinLookup,
          postOfficeError: _postOfficeError,
          onChanged: _onWorkPinChanged,
        ),
        if (_pinLookup.isComplete) ...[
          const SizedBox(height: 18),
          labeledRegistrationField(
            label: l10n.houseNumberLabel,
            requiredMark: true,
            field: TextField(
              key: const Key('houseField'),
              controller: _houseController,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_houseError != null) {
                  setState(() => _houseError = null);
                }
              },
              decoration: registrationInputDecoration(errorText: _houseError),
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
              decoration: registrationInputDecoration(errorText: _streetError),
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
              decoration: registrationInputDecoration(),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('gpsLocationButton'),
              onPressed: _useGpsLocation,
              icon: const Icon(Icons.my_location, size: 18),
              label: Text(l10n.useCurrentGpsLocation),
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 26),
        RegistrationSectionHeader(
          title: l10n.coverageAreasTitle,
          subtitle: l10n.coverageAreasSubtitle,
        ),
        const SizedBox(height: 10),
        if (_coverageLocations.isEmpty)
          Text(
            l10n.coverageEmptyHint,
            style: const TextStyle(color: muted, height: 1.4),
          )
        else
          ..._coverageLocations.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: fieldBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: brandRed, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.value.display,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: ink,
                          height: 1.3,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Key('coverageRemove_${entry.key}'),
                      onPressed: () => _removeCoverageArea(entry.key),
                      icon: const Icon(Icons.close, size: 18, color: muted),
                      tooltip: l10n.removeButton,
                    ),
                  ],
                ),
              ),
            );
          }),
        if (_coverageError != null) ...[
          const SizedBox(height: 4),
          Text(
            _coverageError!,
            style: const TextStyle(color: brandRed, fontSize: 13, height: 1.35),
          ),
        ],
        const SizedBox(height: 12),
        if (_pinLookup.isComplete)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('addWorkCoverageButton'),
              onPressed: _addWorkLocationAsCoverage,
              icon: const Icon(Icons.add_location_alt_outlined, size: 18),
              label: Text(l10n.addWorkLocationAsCoverage),
              style: OutlinedButton.styleFrom(
                foregroundColor: brandRed,
                side: const BorderSide(color: brandRed),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('toggleCoverageFormButton'),
            onPressed: () {
              setState(() => _showCoverageForm = !_showCoverageForm);
            },
            icon: Icon(_showCoverageForm ? Icons.close : Icons.add, size: 18),
            label: Text(
              _showCoverageForm ? _l10n.cancelOption : l10n.addAnotherCoverage,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: ink,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        if (_showCoverageForm) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: fieldBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.coverageFormTitle,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.coverageFormHelper,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: muted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                PincodeLocationField(
                  key: _coveragePinFieldKey,
                  keyPrefix: 'coverage',
                  pincodeLookup: widget.pincodeLookup,
                  initialSnapshot: _coveragePinLookup,
                  postOfficeError: _coveragePostOfficeError,
                  onChanged: _onCoveragePinChanged,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: const Key('addCoverageButton'),
                    onPressed: _addCoverageArea,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(l10n.addCoverageArea),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKycStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.kycVerificationTitle,
          subtitle: l10n.kycVerificationSubtitle,
        ),
        const SizedBox(height: 14),
        _buildKycStatusBanner(l10n),
        const SizedBox(height: 16),
        labeledRegistrationField(
          label: l10n.legalNameLabel,
          requiredMark: true,
          field: TextField(
            key: const Key('kycLegalNameField'),
            controller: _legalNameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_legalNameError != null) {
                setState(() => _legalNameError = null);
              }
            },
            decoration: registrationInputDecoration(
              hint: l10n.fullNameHint,
              errorText: _legalNameError,
            ),
          ),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.aadhaarLabel,
          requiredMark: true,
          field: TextField(
            key: const Key('aadhaarField'),
            controller: _aadhaarController,
            keyboardType: TextInputType.number,
            maxLength: 12,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (_) {
              if (_aadhaarError != null) {
                setState(() => _aadhaarError = null);
              }
            },
            decoration: registrationInputDecoration(
              hint: l10n.aadhaarHint,
              errorText: _aadhaarError,
              hideCounter: true,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.aadhaarHelp,
          style: const TextStyle(fontSize: 12, color: muted, height: 1.35),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.panLabel,
          optionalChip: l10n.optionalField,
          field: TextField(
            key: const Key('panField'),
            controller: _panController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 10,
            textInputAction: TextInputAction.done,
            inputFormatters: <TextInputFormatter>[UpperCaseTextFormatter()],
            onChanged: (_) {
              if (_panError != null) {
                setState(() => _panError = null);
              }
            },
            decoration: registrationInputDecoration(
              hint: l10n.panHint,
              errorText: _panError,
              hideCounter: true,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildDocumentPicker(
          l10n: l10n,
          label: l10n.identityProofLabel,
          requiredMark: true,
          document: _identityProof,
          errorText: _identityProofError,
          pickKeyPrefix: 'identityProof',
          onPick: _pickIdentityProof,
          onRemove: _removeIdentityProof,
        ),
        const SizedBox(height: 16),
        _buildDocumentPicker(
          l10n: l10n,
          label: l10n.addressProofLabel,
          requiredMark: true,
          document: _addressProof,
          errorText: _addressProofError,
          pickKeyPrefix: 'addressProof',
          onPick: _pickAddressProof,
          onRemove: _removeAddressProof,
        ),
      ],
    );
  }

  Widget _buildKycStatusBanner(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fieldBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_user_outlined, color: brandRed, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.kycStatusLabel,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _KycStatusChip(status: _kycStatus, l10n: l10n),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.kycPendingNote,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentPicker({
    required AppLocalizations l10n,
    required String label,
    required bool requiredMark,
    required TechnicianKycDocument? document,
    required String? errorText,
    required String pickKeyPrefix,
    required VoidCallback onPick,
    required VoidCallback onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationFieldLabel(label: label, requiredMark: requiredMark),
        const SizedBox(height: 6),
        if (document == null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: fieldBorder),
            ),
            child: Column(
              children: [
                const Icon(Icons.upload_file_outlined, color: muted, size: 28),
                const SizedBox(height: 8),
                Text(
                  l10n.documentUploadHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: muted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _SourceButton(
                      key: Key('${pickKeyPrefix}CameraButton'),
                      icon: Icons.photo_camera_outlined,
                      label: l10n.cameraOption,
                      onTap: onPick,
                    ),
                    _SourceButton(
                      key: Key('${pickKeyPrefix}GalleryButton'),
                      icon: Icons.photo_library_outlined,
                      label: l10n.galleryOption,
                      onTap: onPick,
                    ),
                    _SourceButton(
                      key: Key('${pickKeyPrefix}FileButton'),
                      icon: Icons.folder_open_outlined,
                      label: l10n.fileOption,
                      onTap: onPick,
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: fieldBorder),
            ),
            child: Row(
              children: [
                _MediaThumbnail(media: document.media, size: 48),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    document.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: ink,
                      height: 1.3,
                    ),
                  ),
                ),
                TextButton(
                  key: Key('${pickKeyPrefix}ChangeButton'),
                  onPressed: onPick,
                  child: Text(
                    l10n.changeButton,
                    style: const TextStyle(color: brandRed),
                  ),
                ),
                IconButton(
                  key: Key('${pickKeyPrefix}RemoveButton'),
                  onPressed: onRemove,
                  icon: const Icon(Icons.close, size: 18, color: muted),
                  tooltip: l10n.removeButton,
                ),
              ],
            ),
          ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText,
            style: const TextStyle(
              color: brandRed,
              fontSize: 12.5,
              height: 1.3,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPhotoStep(AppLocalizations l10n) {
    final photo = _profilePhoto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.profilePhotoTitle,
          subtitle: l10n.profilePhotoSubtitle,
        ),
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: fieldBorder, width: 1.4),
            ),
            clipBehavior: Clip.antiAlias,
            child: photo == null
                ? const Icon(Icons.person_outline, color: muted, size: 72)
                : Image.memory(
                    photo.bytes,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.person_outline,
                      color: muted,
                      size: 72,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.profilePhotoHelp,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted, fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 20),
        if (photo == null) ...[
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              key: const Key('takePhotoButton'),
              onPressed: () async {
                final option = await _showSourceSheet(
                  title: _l10n.choosePhotoSource,
                );
                if (option == null || !mounted) {
                  return;
                }
                final source = _photoSourceOf(option);
                if (source == null) {
                  return;
                }
                final media = await _mediaPicker.pickPhoto(source: source);
                if (media == null || !mounted) {
                  return;
                }
                setState(() {
                  _profilePhoto = media;
                  _photoError = null;
                });
              },
              icon: const Icon(Icons.photo_camera_outlined, size: 20),
              label: Text(l10n.takePhotoButton),
              style: ElevatedButton.styleFrom(
                backgroundColor: brandRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              key: const Key('choosePhotoButton'),
              onPressed: _pickProfilePhoto,
              icon: const Icon(Icons.photo_library_outlined, size: 20),
              label: Text(l10n.choosePhotoButton),
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ] else
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    key: const Key('changePhotoButton'),
                    onPressed: _pickProfilePhoto,
                    icon: const Icon(Icons.swap_horiz, size: 20),
                    label: Text(l10n.changePhotoButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: brandRed,
                      side: const BorderSide(color: brandRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    key: const Key('removePhotoButton'),
                    onPressed: _removeProfilePhoto,
                    icon: const Icon(Icons.delete_outline, size: 20),
                    label: Text(l10n.removePhotoButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: muted,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (_photoError != null) ...[
          const SizedBox(height: 12),
          Text(
            _photoError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: brandRed, fontSize: 13, height: 1.35),
          ),
        ],
      ],
    );
  }

  /// Shared photo picker used by step 1 (compact) and step 5 (full).
  Widget _buildPhotoSection(AppLocalizations l10n, {required bool compact}) {
    if (!compact) {
      return _buildPhotoStep(l10n);
    }
    final photo = _profilePhoto;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fieldBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: chipBackground,
            ),
            child: photo == null
                ? const Icon(Icons.person_outline, color: muted, size: 26)
                : Image.memory(
                    photo.bytes,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.person_outline,
                      color: muted,
                      size: 26,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.profilePhotoTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  photo?.name ?? l10n.photoNotAdded,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: muted),
                ),
              ],
            ),
          ),
          TextButton(
            key: const Key('compactPhotoButton'),
            onPressed: photo == null
                ? _pickProfilePhoto
                : () => _goToStep(_photoStep),
            child: Text(
              photo == null ? l10n.addButton : l10n.changeButton,
              style: const TextStyle(color: brandRed),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep(AppLocalizations l10n) {
    final data = _currentData();
    final address = data.workAddress;
    final invalid = _firstInvalidStep() != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.registrationReviewIntro,
          style: const TextStyle(color: muted, fontSize: 13.5, height: 1.4),
        ),
        const SizedBox(height: 16),
        _ReviewSection(
          title: l10n.personalDetailsLabel,
          step: _personalStep,
          onEdit: _goToStep,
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
            RegistrationReviewRow(
              label: l10n.profilePhotoTitle,
              value: data.profilePhoto?.name ?? l10n.notAddedLabel,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.selectedServicesLabel,
          step: _servicesStep,
          onEdit: _goToStep,
          children: [
            RegistrationReviewRow(
              label: l10n.categoriesLabel,
              value: data.serviceCategoryIds
                  .map((id) => _categoryName(id, l10n))
                  .join(', '),
            ),
            RegistrationReviewRow(
              label: l10n.subcategoriesLabel,
              value: data.serviceSubcategoryIds
                  .map(_subcategoryNameById)
                  .join(', '),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.addressAndCoverageLabel,
          step: _workLocationStep,
          onEdit: _goToStep,
          children: [
            if (address != null) ...[
              RegistrationReviewRow(
                label: l10n.workAddressLabel,
                value: [
                  address.streetLine,
                  address.area,
                  address.city,
                  address.state,
                  address.pincode,
                ].where((part) => part.trim().isNotEmpty).join(', '),
              ),
            ] else
              RegistrationReviewRow(
                label: l10n.workAddressLabel,
                value: l10n.notAddedLabel,
              ),
            RegistrationReviewRow(
              label: l10n.coverageAreasTitle,
              value: data.coverageLocations.isEmpty
                  ? l10n.notAddedLabel
                  : data.coverageLocations
                        .map((location) => location.display)
                        .join('\n'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.kycDetailsLabel,
          step: _kycStep,
          onEdit: _goToStep,
          children: [
            RegistrationReviewRow(
              label: l10n.legalNameLabel,
              value: data.kyc.legalName,
            ),
            RegistrationReviewRow(
              label: l10n.aadhaarLabel,
              value: _maskedIdentity(data.kyc.aadhaarNumber),
            ),
            RegistrationReviewRow(
              label: l10n.panLabel,
              value: data.kyc.panNumber.isEmpty
                  ? l10n.notApplicableLabel
                  : _maskedIdentity(data.kyc.panNumber),
            ),
            RegistrationReviewRow(
              label: l10n.identityProofLabel,
              value: data.kyc.identityProof?.fileName ?? l10n.notAddedLabel,
            ),
            RegistrationReviewRow(
              label: l10n.addressProofLabel,
              value: data.kyc.addressProof?.fileName ?? l10n.notAddedLabel,
            ),
            RegistrationReviewRow(
              label: l10n.kycStatusLabel,
              value: _kycStatusLabel(data.kycStatus, l10n),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.profilePhotoTitle,
          step: _photoStep,
          onEdit: _goToStep,
          children: [
            if (data.profilePhoto != null)
              Row(
                children: [
                  _MediaThumbnail(media: data.profilePhoto!, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      data.profilePhoto!.name,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              )
            else
              RegistrationReviewRow(
                label: l10n.profilePhotoTitle,
                value: l10n.notAddedLabel,
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (invalid)
          Text(
            l10n.reviewIncompleteHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: brandRed, fontSize: 13, height: 1.4),
          ),
      ],
    );
  }

  String _maskedIdentity(String value) {
    final clean = value.trim();
    if (clean.length <= 4) return clean.isEmpty ? '—' : '••••';
    return '${'•' * (clean.length - 4)}${clean.substring(clean.length - 4)}';
  }

  String _kycStatusLabel(KycStatus status, AppLocalizations l10n) {
    switch (status) {
      case KycStatus.verified:
        return l10n.kycStatusVerified;
      case KycStatus.rejected:
        return l10n.kycStatusRejected;
      case KycStatus.pending:
        return l10n.kycStatusPending;
    }
  }

  Widget _buildSuccessStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: brandRed.withValues(alpha: 0.10),
            ),
            child: const Icon(
              Icons.check_circle_outline,
              color: brandRed,
              size: 52,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          l10n.registrationSuccessTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: ink,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: fieldBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SuccessNote(
                icon: Icons.upload_rounded,
                text: l10n.registrationSubmittedNote,
              ),
              const SizedBox(height: 14),
              _SuccessNote(
                icon: Icons.hourglass_bottom,
                text: l10n.kycVerificationPendingNote,
              ),
              const SizedBox(height: 14),
              _SuccessNote(
                icon: Icons.lock_outline,
                text: l10n.dashboardRestrictedNote,
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            if (_submittedAccount != null) ...[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('successDashboardButton'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => IndividualTechnicianDashboard(
                        account: _submittedAccount!,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.dashboard_outlined),
                  label: const Text('Dashboard'),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  key: const Key('successDoneButton'),
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(l10n.doneButton),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Uppercases PAN input while typing.
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

enum _StepDotState { done, current, todo }

class _StepDot extends StatelessWidget {
  const _StepDot({required this.number, required this.state});

  final int number;
  final _StepDotState state;

  @override
  Widget build(BuildContext context) {
    final isDone = state == _StepDotState.done;
    final isCurrent = state == _StepDotState.current;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? brandRed : Colors.white,
        border: Border.all(
          color: isCurrent || isDone ? brandRed : fieldBorder,
          width: isCurrent ? 1.8 : 1.2,
        ),
      ),
      child: Center(
        child: isDone
            ? const Icon(Icons.check, size: 15, color: Colors.white)
            : Text(
                '$number',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isCurrent ? brandRed : muted,
                ),
              ),
      ),
    );
  }
}

class _SubcategoryChip extends StatelessWidget {
  const _SubcategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? brandRed.withValues(alpha: 0.10) : chipBackground,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check, size: 14, color: brandRed),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? brandRed : ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionChip extends StatelessWidget {
  const _SelectionChip({
    super.key,
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4, top: 6, bottom: 6),
      decoration: BoxDecoration(
        color: brandRed.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: brandRed.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: brandRed,
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onRemove,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close, size: 15, color: brandRed),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _MediaThumbnail extends StatelessWidget {
  const _MediaThumbnail({required this.media, required this.size});

  final PickedMedia media;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: chipBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: media.looksLikeImage
          ? Image.memory(
              media.bytes,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.description_outlined,
                color: muted,
                size: 22,
              ),
            )
          : const Icon(Icons.description_outlined, color: muted, size: 22),
    );
  }
}

class _KycStatusChip extends StatelessWidget {
  const _KycStatusChip({required this.status, required this.l10n});

  final KycStatus status;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;
    switch (status) {
      case KycStatus.verified:
        color = AppColors.success;
        label = l10n.kycStatusVerified;
      case KycStatus.rejected:
        color = AppColors.error;
        label = l10n.kycStatusRejected;
      case KycStatus.pending:
        color = AppColors.warning;
        label = l10n.kycStatusPending;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({
    required this.title,
    required this.step,
    required this.onEdit,
    required this.children,
  });

  final String title;
  final int step;
  final ValueChanged<int> onEdit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ),
              TextButton.icon(
                key: Key('editStep$step'),
                onPressed: () => onEdit(step),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text(
                  AppLocalizations.of(context)!.editRegistration,
                  style: const TextStyle(
                    color: brandRed,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: brandRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _SuccessNote extends StatelessWidget {
  const _SuccessNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: brandRed),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: ink, fontSize: 13.5, height: 1.45),
          ),
        ),
      ],
    );
  }
}
