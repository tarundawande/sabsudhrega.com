import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sabsudhrega_frontend/features/auth/data/company_registration_draft_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/company_registration_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/company_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/customer_registration_data.dart';
import 'package:sabsudhrega_frontend/features/auth/data/postal_pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/registration_media_picker.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/pincode_location_field.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:sabsudhrega_frontend/core/validation/contact_validators.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/registration_form_widgets.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_dashboard.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';

class ServiceProviderCompanyRegistrationScreen extends StatefulWidget {
  const ServiceProviderCompanyRegistrationScreen({
    super.key,
    this.verifiedMobile,
    this.verifiedEmail,
    this.pincodeLookup,
    this.serviceCatalog,
    this.mediaPicker,
    this.draftStore,
  });

  final String? verifiedMobile;
  final String? verifiedEmail;
  final PincodeLookupRepository? pincodeLookup;
  final ServiceCatalogRepository? serviceCatalog;
  final RegistrationMediaPicker? mediaPicker;
  final CompanyRegistrationDraftStore? draftStore;

  @override
  State<ServiceProviderCompanyRegistrationScreen> createState() =>
      _ServiceProviderCompanyRegistrationScreenState();
}

enum _SourceOption { camera, gallery, file }

class _ServiceProviderCompanyRegistrationScreenState
    extends State<ServiceProviderCompanyRegistrationScreen> {
  static const int _companyStep = 0;
  static const int _authorizedStep = 1;
  static const int _servicesStep = 2;
  static const int _branchesStep = 3;
  static const int _teamsStep = 4;
  static const int _kycStep = 5;
  static const int _reviewStep = 6;
  static const int _successStep = 7;

  final TextEditingController _registeredNameController =
      TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  BusinessType _businessType = BusinessType.proprietorship;
  PickedMedia? _companyLogo;
  String? _registeredNameError;
  String? _yearError;
  String? _websiteError;

  final TextEditingController _authorizedNameController =
      TextEditingController();
  AuthorizedPersonDesignation _designation = AuthorizedPersonDesignation.owner;
  final TextEditingController _alternateContactController =
      TextEditingController();
  String? _authorizedNameError;
  String? _alternateContactError;

  List<ServiceCategory> _catalog = const <ServiceCategory>[];
  bool _catalogLoading = true;
  bool _catalogError = false;
  String? _servicesError;
  String? _expandedCategoryId;
  final Set<String> _selectedCategoryIds = <String>{};
  final Set<String> _selectedSubcategoryIds = <String>{};
  final TextEditingController _serviceSearchController =
      TextEditingController();

  final List<CompanyBranch> _branches = <CompanyBranch>[];
  bool _showBranchForm = false;
  String? _editingBranchId;
  final TextEditingController _branchNameController = TextEditingController();
  final TextEditingController _branchContactController =
      TextEditingController();
  final TextEditingController _branchPhoneController = TextEditingController();
  final TextEditingController _branchEmailController = TextEditingController();
  final TextEditingController _branchHouseController = TextEditingController();
  final TextEditingController _branchBuildingController =
      TextEditingController();
  final TextEditingController _branchStreetController = TextEditingController();
  final TextEditingController _branchLandmarkController =
      TextEditingController();
  final GlobalKey<PincodeLocationFieldState> _branchPinFieldKey =
      GlobalKey<PincodeLocationFieldState>();
  PincodeLookupSnapshot _branchPinLookup = const PincodeLookupSnapshot();
  String? _branchResolvedPin;
  bool _branchIsPrimary = false;
  String? _branchNameError;
  String? _branchPinError;
  String? _branchHouseError;
  String? _branchStreetError;
  String? _branchPhoneError;
  String? _branchEmailError;
  String? _branchesError;

  final List<ServiceCoverageArea> _coverageAreas = <ServiceCoverageArea>[];
  bool _showCoverageForm = false;
  final GlobalKey<PincodeLocationFieldState> _coveragePinFieldKey =
      GlobalKey<PincodeLocationFieldState>();
  PincodeLookupSnapshot _coveragePinLookup = const PincodeLookupSnapshot();
  String? _coveragePostOfficeError;
  String? _coverageError;

  final List<CompanyTeam> _teams = <CompanyTeam>[];
  bool _showTeamForm = false;
  String? _editingTeamId;
  final TextEditingController _teamNameController = TextEditingController();
  final TextEditingController _teamLeaderNameController =
      TextEditingController();
  final TextEditingController _teamLeaderPhoneController =
      TextEditingController();
  final TextEditingController _teamLeaderEmailController =
      TextEditingController();
  final Set<String> _teamSpecializationIds = <String>{};
  String? _selectedTeamBranchId;
  String? _teamNameError;
  String? _teamLeaderPhoneError;
  String? _teamLeaderEmailError;

  final TextEditingController _companyPanController = TextEditingController();
  final TextEditingController _gstinController = TextEditingController();
  final List<CompanyKycDocument> _kycDocuments = <CompanyKycDocument>[];
  String? _companyPanError;
  String? _gstinError;
  String? _kycDocsError;

  final ScrollController _scrollController = ScrollController();
  int _step = _companyStep;
  late final ServiceCatalogRepository _catalogRepository;
  late final RegistrationMediaPicker _mediaPicker;
  late final CompanyRegistrationDraftStore _draftStore;
  late final bool _ownsCatalog;
  late final bool _ownsMediaPicker;
  late final PincodeLookupRepository _pincodeLookup;
  late final bool _ownsPincodeLookup;
  final CompanyRegistrationRepository _registrationRepository =
      const CompanyRegistrationRepository();
  DemoAccount? _submittedAccount;

  int _branchCounter = 0;
  int _coverageCounter = 0;
  int _teamCounter = 0;

  @override
  void initState() {
    super.initState();
    _ownsCatalog = widget.serviceCatalog == null;
    _catalogRepository =
        widget.serviceCatalog ?? const LocalDemoServiceCatalogRepository();
    _ownsMediaPicker = widget.mediaPicker == null;
    _mediaPicker = widget.mediaPicker ?? DeviceRegistrationMediaPicker();
    _draftStore = widget.draftStore ?? const CompanyRegistrationDraftStore();
    _ownsPincodeLookup = widget.pincodeLookup == null;
    _pincodeLookup = widget.pincodeLookup ?? PostalPincodeLookupRepository();
    _loadCatalog();
    _restoreDraft();
  }

  @override
  void dispose() {
    if (_ownsCatalog) _catalogRepository.close();
    if (_ownsMediaPicker) _mediaPicker.close();
    if (_ownsPincodeLookup) _pincodeLookup.close();
    for (final c in <TextEditingController>[
      _registeredNameController,
      _displayNameController,
      _yearController,
      _websiteController,
      _descriptionController,
      _authorizedNameController,
      _alternateContactController,
      _serviceSearchController,
      _branchNameController,
      _branchContactController,
      _branchPhoneController,
      _branchEmailController,
      _branchHouseController,
      _branchBuildingController,
      _branchStreetController,
      _branchLandmarkController,
      _teamNameController,
      _teamLeaderNameController,
      _teamLeaderPhoneController,
      _teamLeaderEmailController,
      _companyPanController,
      _gstinController,
    ]) {
      c.dispose();
    }
    _scrollController.dispose();
    super.dispose();
  }

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  Future<void> _loadCatalog() async {
    try {
      final categories = await _catalogRepository.loadCategories();
      if (!mounted) return;
      setState(() {
        _catalog = categories;
        _catalogLoading = false;
        _catalogError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _catalogLoading = false;
        _catalogError = true;
      });
    }
  }

  Future<void> _saveDraft() async {
    if (_step >= _successStep) return;
    await _draftStore.save(_currentData());
  }

  Future<void> _restoreDraft() async {
    final draft = await _draftStore.load();
    if (draft == null || !mounted) return;
    final data = draft.data;
    setState(() {
      final company = data.company;
      if (company.registeredName.trim().isNotEmpty) {
        _registeredNameController.text = company.registeredName.trim();
      }
      _displayNameController.text = company.displayName;
      _businessType = company.businessType;
      if (company.yearOfEstablishment != null) {
        _yearController.text = company.yearOfEstablishment.toString();
      }
      _websiteController.text = company.website;
      _descriptionController.text = company.description;

      final person = data.authorizedPerson;
      if (person.fullName.trim().isNotEmpty) {
        _authorizedNameController.text = person.fullName.trim();
      }
      _designation = person.designation;
      _alternateContactController.text = person.alternateContact;

      _selectedCategoryIds
        ..clear()
        ..addAll(data.selectedCategoryIds);
      _selectedSubcategoryIds
        ..clear()
        ..addAll(data.selectedSubcategoryIds);

      _branches
        ..clear()
        ..addAll(data.branches);
      _coverageAreas
        ..clear()
        ..addAll(data.coverageAreas);
      _teams
        ..clear()
        ..addAll(data.teams);

      final kyc = data.kyc;
      _companyPanController.text = kyc.companyPan;
      _gstinController.text = kyc.gstin;
      _kycDocuments
        ..clear()
        ..addAll(kyc.documents);
    });

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.draftRestoredMessage)));
    }
  }

  CompanyRegistrationData _currentData() {
    final selections = <CompanyServiceSelection>[];
    for (final categoryId in _selectedCategoryIds) {
      final subcategories = _selectedSubcategoryIds.where((id) {
        final category = _categoryById(categoryId);
        return category != null &&
            category.subcategories.any((sub) => sub.id == id);
      }).toList();
      selections.add(
        CompanyServiceSelection(
          categoryId: categoryId,
          subcategoryIds: subcategories,
        ),
      );
    }
    return CompanyRegistrationData(
      company: CompanyProfile(
        registeredName: _registeredNameController.text.trim(),
        displayName: _displayNameController.text.trim(),
        businessType: _businessType,
        yearOfEstablishment: int.tryParse(_yearController.text.trim()),
        logo: _companyLogo,
        website: _websiteController.text.trim(),
        description: _descriptionController.text.trim(),
      ),
      authorizedPerson: AuthorizedRepresentative(
        fullName: _authorizedNameController.text.trim(),
        designation: _designation,
        verifiedMobile: widget.verifiedMobile,
        verifiedEmail: widget.verifiedEmail,
        alternateContact: _alternateContactController.text.trim(),
      ),
      serviceSelections: selections,
      branches: List<CompanyBranch>.from(_branches),
      coverageAreas: List<ServiceCoverageArea>.from(_coverageAreas),
      teams: List<CompanyTeam>.from(_teams),
      kyc: CompanyKycDetails(
        companyPan: _companyPanController.text.trim().toUpperCase(),
        gstin: _gstinController.text.trim().toUpperCase(),
        documents: List<CompanyKycDocument>.from(_kycDocuments),
        status: CompanyKycStatus.pending,
      ),
    );
  }

  bool _validateStep(int step) {
    switch (step) {
      case _companyStep:
        return _validateCompany();
      case _authorizedStep:
        return _validateAuthorized();
      case _servicesStep:
        return _validateServices();
      case _branchesStep:
        return _validateBranches();
      case _teamsStep:
        return true;
      case _kycStep:
        return _validateKyc();
      default:
        return true;
    }
  }

  bool _validateCompany() {
    final name = _registeredNameController.text.trim();
    final yearText = _yearController.text.trim();
    final website = _websiteController.text.trim();
    setState(() {
      if (name.isEmpty) {
        _registeredNameError = _l10n.registeredCompanyNameRequired;
      } else if (name.length < 2) {
        _registeredNameError = _l10n.fullNameInvalidError;
      } else {
        _registeredNameError = null;
      }
      if (yearText.isEmpty) {
        _yearError = null;
      } else {
        final year = int.tryParse(yearText);
        final now = DateTime.now().year;
        _yearError = (year == null || year < 1800 || year > now)
            ? _l10n.yearOfEstablishmentInvalid
            : null;
      }
      if (website.isEmpty) {
        _websiteError = null;
      } else {
        final uri = Uri.tryParse(website);
        _websiteError = (uri == null || !uri.hasScheme || uri.host.isEmpty)
            ? _l10n.websiteInvalid
            : null;
      }
    });
    return _registeredNameError == null &&
        _yearError == null &&
        _websiteError == null;
  }

  bool _validateAuthorized() {
    final name = _authorizedNameController.text.trim();
    final alternate = _alternateContactController.text.trim();
    setState(() {
      if (name.isEmpty) {
        _authorizedNameError = _l10n.fullNameRequired;
      } else if (name.length < 2) {
        _authorizedNameError = _l10n.fullNameInvalidError;
      } else {
        _authorizedNameError = null;
      }
      if (alternate.isEmpty) {
        _alternateContactError = null;
      } else if (alternate.contains('@')) {
        _alternateContactError = EmailValidator.validate(
          alternate,
          required: false,
          l10n: _l10n,
        );
      } else {
        _alternateContactError = PhoneValidator.validate(
          alternate,
          IsoCode.IN,
          required: false,
          l10n: _l10n,
        );
      }
    });
    return _authorizedNameError == null && _alternateContactError == null;
  }

  bool _validateServices() {
    setState(() {
      if (_selectedCategoryIds.isEmpty || _selectedSubcategoryIds.isEmpty) {
        _servicesError = _l10n.servicesRequiredError;
      } else {
        _servicesError = null;
      }
    });
    return _servicesError == null;
  }

  bool _validateBranches() {
    setState(() {
      if (_branches.isEmpty) {
        _branchesError = _l10n.atLeastOneBranchError;
      } else if (!_branches.any((branch) => branch.isPrimary)) {
        _branchesError = _l10n.primaryBranchRequiredError;
      } else {
        _branchesError = null;
      }
      if (_coverageAreas.isEmpty) {
        _coverageError = _l10n.coverageRequiredError;
      } else {
        _coverageError = null;
      }
    });
    return _branchesError == null && _coverageError == null;
  }

  bool _validateKyc() {
    final pan = _companyPanController.text.trim().toUpperCase();
    final gstin = _gstinController.text.trim().toUpperCase();
    setState(() {
      if (pan.isEmpty) {
        _companyPanError = _l10n.requiredField;
      } else {
        _companyPanError = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(pan)
            ? null
            : _l10n.companyPanInvalid;
      }
      if (gstin.isEmpty) {
        _gstinError = null;
      } else {
        _gstinError =
            RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$')
                .hasMatch(gstin)
            ? null
            : _l10n.gstinInvalid;
      }
      final hasCert = _kycDocuments.any(
        (d) => d.type == CompanyKycDocumentType.registrationCertificate,
      );
      final hasId = _kycDocuments.any(
        (d) => d.type == CompanyKycDocumentType.authorizedPersonId,
      );
      final hasAddress = _kycDocuments.any(
        (d) => d.type == CompanyKycDocumentType.businessAddressProof,
      );
      if (!hasCert || !hasId || !hasAddress) {
        _kycDocsError = _l10n.requiredDocumentsMissingError;
      } else {
        _kycDocsError = null;
      }
    });
    return _companyPanError == null &&
        _gstinError == null &&
        _kycDocsError == null;
  }

  int? _firstInvalidStep() {
    if (_registeredNameController.text.trim().length < 2) {
      return _companyStep;
    }
    if (_authorizedNameController.text.trim().length < 2) {
      return _authorizedStep;
    }
    if (_selectedCategoryIds.isEmpty || _selectedSubcategoryIds.isEmpty) {
      return _servicesStep;
    }
    if (_branches.isEmpty ||
        !_branches.any((b) => b.isPrimary) ||
        _coverageAreas.isEmpty) {
      return _branchesStep;
    }
    final pan = _companyPanController.text.trim().toUpperCase();
    if (pan.isEmpty || !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(pan)) {
      return _kycStep;
    }
    final hasCert = _kycDocuments.any(
      (d) => d.type == CompanyKycDocumentType.registrationCertificate,
    );
    final hasId = _kycDocuments.any(
      (d) => d.type == CompanyKycDocumentType.authorizedPersonId,
    );
    final hasAddress = _kycDocuments.any(
      (d) => d.type == CompanyKycDocumentType.businessAddressProof,
    );
    if (!hasCert || !hasId || !hasAddress) {
      return _kycStep;
    }
    return null;
  }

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
    if (!_validateStep(_step)) return;
    _goToStep(_step + 1);
  }

  Future<void> _continueLater() async {
    await _saveDraft();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_l10n.draftSavedMessage)));
    Navigator.of(context).maybePop();
  }

  Future<void> _submit() async {
    final invalidStep = _firstInvalidStep();
    if (invalidStep != null) {
      setState(() => _step = invalidStep);
      _validateStep(invalidStep);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_l10n.completeAllSectionsMessage)));
      return;
    }
    try {
      final record = await _registrationRepository.submit(_currentData());
      _submittedAccount = await DemoSessionStore.load();
      if (_submittedAccount?.id != record.accountId) {
        throw StateError('Local company account was not created');
      }
      await _draftStore.clear();
      if (mounted) setState(() => _step = _successStep);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit registration: $error')),
        );
      }
    }
  }

  ServiceCategory? _categoryById(String id) {
    for (final category in _catalog) {
      if (category.id == id) return category;
    }
    return null;
  }

  String _categoryName(String id) {
    final category = _categoryById(id);
    if (category == null) return id;
    return category.localized(Localizations.localeOf(context).languageCode);
  }

  String _subcategoryNameById(String id) {
    for (final category in _catalog) {
      for (final sub in category.subcategories) {
        if (sub.id == id) {
          return sub.localized(Localizations.localeOf(context).languageCode);
        }
      }
    }
    return id;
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

  List<ServiceCategory> get _filteredCategories {
    final query = _serviceSearchController.text.trim().toLowerCase();
    if (query.isEmpty) return _catalog;
    return _catalog.where((category) {
      if (category.name.toLowerCase().contains(query)) return true;
      final nameHi = category.nameHi?.toLowerCase() ?? '';
      if (nameHi.contains(query)) return true;
      return category.subcategories.any(
        (subcategory) =>
            subcategory.name.toLowerCase().contains(query) ||
            (subcategory.nameHi?.toLowerCase() ?? '').contains(query),
      );
    }).toList();
  }

  // Branch helpers
  void _resetBranchForm() {
    _editingBranchId = null;
    _branchNameController.clear();
    _branchContactController.clear();
    _branchPhoneController.clear();
    _branchEmailController.clear();
    _branchHouseController.clear();
    _branchBuildingController.clear();
    _branchStreetController.clear();
    _branchLandmarkController.clear();
    _branchPinLookup = const PincodeLookupSnapshot();
    _branchResolvedPin = null;
    _branchIsPrimary = _branches.isEmpty;
    _branchNameError = null;
    _branchPinError = null;
    _branchHouseError = null;
    _branchStreetError = null;
    _branchPhoneError = null;
    _branchEmailError = null;
    _branchPinFieldKey.currentState?.clear();
  }

  void _openBranchForm({CompanyBranch? existing}) {
    if (existing != null) {
      _editingBranchId = existing.id;
      _branchNameController.text = existing.name;
      _branchContactController.text = existing.contactPerson;
      _branchPhoneController.text = existing.phone;
      _branchEmailController.text = existing.email;
      _branchIsPrimary = existing.isPrimary;
      final address = existing.address;
      if (address != null && address.pincode.length == 6) {
        _branchPinLookup = PincodeLookupSnapshot(
          pin: address.pincode,
          isComplete: true,
          state: address.state,
          district: address.city,
          area: address.area,
        );
        _branchResolvedPin = address.pincode;
        _branchHouseController.text = address.house;
        _branchBuildingController.text = address.building;
        _branchStreetController.text = address.street;
        _branchLandmarkController.text = address.landmark;
      } else {
        _branchPinLookup = const PincodeLookupSnapshot();
        _branchResolvedPin = null;
      }
    } else {
      _resetBranchForm();
      _branchIsPrimary = _branches.isEmpty;
    }
    setState(() => _showBranchForm = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _branchPinFieldKey.currentState?.adopt(_branchPinLookup);
    });
  }

  void _closeBranchForm() {
    setState(() => _showBranchForm = false);
    _resetBranchForm();
  }

  void _saveBranch() {
    final name = _branchNameController.text.trim();
    setState(() {
      _branchNameError = name.isEmpty ? _l10n.requiredField : null;
    });
    final pinValid = _branchPinFieldKey.currentState?.validate() ?? false;
    final snapshot = _branchPinLookup;
    final branchPhone = _branchPhoneController.text.trim();
    final branchEmail = _branchEmailController.text.trim();
    setState(() {
      if (pinValid && snapshot.hasMultiplePostOffices) {
        _branchPinError = snapshot.selectedPostOfficeIndex == null
            ? _l10n.postOfficeRequiredError
            : null;
      } else {
        _branchPinError = null;
      }
      _branchHouseError = _branchHouseController.text.trim().isEmpty
          ? _l10n.houseNumberRequiredError
          : null;
      _branchStreetError = _branchStreetController.text.trim().isEmpty
          ? _l10n.streetRequiredError
          : null;
      if (branchPhone.isEmpty) {
        _branchPhoneError = null;
      } else {
        _branchPhoneError = PhoneValidator.validate(
          branchPhone,
          IsoCode.IN,
          required: false,
          l10n: _l10n,
        );
      }
      if (branchEmail.isEmpty) {
        _branchEmailError = null;
      } else {
        _branchEmailError = EmailValidator.validate(
          branchEmail,
          required: false,
          l10n: _l10n,
        );
      }
    });
    if (_branchNameError != null ||
        !pinValid ||
        _branchPinError != null ||
        _branchHouseError != null ||
        _branchStreetError != null ||
        _branchPhoneError != null ||
        _branchEmailError != null ||
        !snapshot.isComplete) {
      return;
    }

    final address = CustomerAddress(
      label: 'office',
      state: snapshot.state,
      city: snapshot.district,
      area: snapshot.area,
      pincode: snapshot.pin,
      house: _branchHouseController.text.trim(),
      building: _branchBuildingController.text.trim(),
      street: _branchStreetController.text.trim(),
      landmark: _branchLandmarkController.text.trim(),
      fullAddress: <String>[
        _branchHouseController.text.trim(),
        _branchBuildingController.text.trim(),
        _branchStreetController.text.trim(),
        _branchLandmarkController.text.trim(),
      ].where((v) => v.isNotEmpty).join(', '),
      isDefault: false,
    );

    final id = _editingBranchId ?? 'branch_${_branchCounter++}';
    final branch = CompanyBranch(
      id: id,
      name: name,
      contactPerson: _branchContactController.text.trim(),
      phone: _branchPhoneController.text.trim(),
      email: _branchEmailController.text.trim(),
      address: address,
      isPrimary: _branchIsPrimary,
    );

    setState(() {
      if (_editingBranchId != null) {
        final index = _branches.indexWhere((b) => b.id == _editingBranchId);
        if (index >= 0) _branches[index] = branch;
      } else {
        if (branch.isPrimary) {
          for (var i = 0; i < _branches.length; i++) {
            _branches[i] = _branches[i].copyWith(isPrimary: false);
          }
        }
        _branches.add(branch);
      }
      if (branch.isPrimary) {
        for (var i = 0; i < _branches.length; i++) {
          if (_branches[i].id != branch.id) {
            _branches[i] = _branches[i].copyWith(isPrimary: false);
          }
        }
      }
      _branchesError = null;
      _showBranchForm = false;
    });
    _resetBranchForm();
  }

  void _removeBranch(String id) {
    setState(() {
      _branches.removeWhere((b) => b.id == id);
      if (_branches.isNotEmpty && !_branches.any((b) => b.isPrimary)) {
        _branches[0] = _branches[0].copyWith(isPrimary: true);
      }
      if (_branches.isEmpty) {
        _branchesError = _l10n.atLeastOneBranchError;
      }
    });
  }

  void _setPrimaryBranch(String id) {
    setState(() {
      for (var i = 0; i < _branches.length; i++) {
        _branches[i] = _branches[i].copyWith(isPrimary: _branches[i].id == id);
      }
    });
  }

  // Coverage helpers
  void _onCoveragePinChanged(PincodeLookupSnapshot snapshot) {
    setState(() {
      _coveragePinLookup = snapshot;
      if (snapshot.selectedPostOfficeIndex != null) {
        _coveragePostOfficeError = null;
      }
    });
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
    if (!valid || needsPostOffice || !snapshot.isComplete) return;
    if (_coverageAreas.any(
      (a) =>
          a.pincode == snapshot.pin &&
          a.area.toLowerCase() == snapshot.area.toLowerCase(),
    )) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.coverageAlreadyAdded)));
      return;
    }
    setState(() {
      _coverageAreas.add(
        ServiceCoverageArea(
          id: 'coverage_${_coverageCounter++}',
          state: snapshot.state,
          city: snapshot.district,
          area: snapshot.area,
          pincode: snapshot.pin,
          source: 'manual',
        ),
      );
      _coverageError = null;
      _showCoverageForm = false;
    });
    _coveragePinFieldKey.currentState?.clear();
    setState(() => _coveragePinLookup = const PincodeLookupSnapshot());
  }

  // Team helpers
  void _resetTeamForm() {
    _editingTeamId = null;
    _teamNameController.clear();
    _teamLeaderNameController.clear();
    _teamLeaderPhoneController.clear();
    _teamLeaderEmailController.clear();
    _teamSpecializationIds.clear();
    _selectedTeamBranchId = null;
    _teamNameError = null;
    _teamLeaderPhoneError = null;
    _teamLeaderEmailError = null;
  }

  void _openTeamForm({CompanyTeam? existing}) {
    if (existing != null) {
      _editingTeamId = existing.id;
      _teamNameController.text = existing.name;
      _teamLeaderNameController.text = existing.leaderName;
      _teamLeaderPhoneController.text = existing.leaderPhone;
      _teamLeaderEmailController.text = existing.leaderEmail;
      _teamSpecializationIds
        ..clear()
        ..addAll(existing.specializationIds);
      _selectedTeamBranchId = existing.branchId;
    } else {
      _resetTeamForm();
    }
    setState(() => _showTeamForm = true);
  }

  void _closeTeamForm() {
    setState(() => _showTeamForm = false);
    _resetTeamForm();
  }

  void _saveTeam() {
    final name = _teamNameController.text.trim();
    final phone = _teamLeaderPhoneController.text.trim();
    final email = _teamLeaderEmailController.text.trim();
    setState(() {
      _teamNameError = name.isEmpty ? _l10n.requiredField : null;
      if (phone.isEmpty) {
        _teamLeaderPhoneError = null;
      } else {
        _teamLeaderPhoneError = PhoneValidator.validate(
          phone,
          IsoCode.IN,
          required: false,
          l10n: _l10n,
        );
      }
      if (email.isEmpty) {
        _teamLeaderEmailError = null;
      } else {
        _teamLeaderEmailError = EmailValidator.validate(
          email,
          required: false,
          l10n: _l10n,
        );
      }
    });
    if (_teamNameError != null ||
        _teamLeaderPhoneError != null ||
        _teamLeaderEmailError != null) {
      return;
    }
    final id = _editingTeamId ?? 'team_${_teamCounter++}';
    final team = CompanyTeam(
      id: id,
      name: name,
      specializationIds: List<String>.from(_teamSpecializationIds),
      leaderName: _teamLeaderNameController.text.trim(),
      leaderPhone: _teamLeaderPhoneController.text.trim(),
      leaderEmail: _teamLeaderEmailController.text.trim(),
      branchId: _selectedTeamBranchId,
    );
    setState(() {
      if (_editingTeamId != null) {
        final index = _teams.indexWhere((t) => t.id == _editingTeamId);
        if (index >= 0) _teams[index] = team;
      } else {
        _teams.add(team);
      }
      _showTeamForm = false;
    });
    _resetTeamForm();
  }

  void _removeTeam(String id) {
    setState(() => _teams.removeWhere((t) => t.id == id));
  }

  // KYC helpers
  void _removeKycDocument(CompanyKycDocumentType type) {
    setState(() {
      _kycDocuments.removeWhere((d) => d.type == type);
    });
  }

  Future<void> _pickKycDocument(CompanyKycDocumentType type) async {
    final option = await _showSourceSheet(
      title: _l10n.chooseDocumentSource,
      includeFile: true,
    );
    if (option == null || !mounted) return;
    final media = option == _SourceOption.file
        ? await _mediaPicker.pickDocument()
        : await _mediaPicker.pickPhoto(source: _photoSourceOf(option)!);
    if (media == null || !mounted) return;
    setState(() {
      _kycDocuments.removeWhere((d) => d.type == type);
      _kycDocuments.add(CompanyKycDocument(type: type, media: media));
      _kycDocsError = null;
    });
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

  Future<void> _pickLogo() async {
    final option = await _showSourceSheet(title: _l10n.choosePhotoSource);
    if (option == null || !mounted) return;
    final source = _photoSourceOf(option);
    if (source == null) return;
    final media = await _mediaPicker.pickPhoto(source: source);
    if (media == null || !mounted) return;
    setState(() => _companyLogo = media);
  }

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
          l10n.serviceProviderCompanyRegistrationTitle,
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
                  if (_submittedAccount != null) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('successDashboardButton'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ServiceProviderCompanyDashboard(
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

  String _stepTitle(AppLocalizations l10n) {
    switch (_step) {
      case _companyStep:
        return l10n.companyBasicDetailsTitle;
      case _authorizedStep:
        return l10n.authorizedPersonTitle;
      case _servicesStep:
        return l10n.selectServicesTitle;
      case _branchesStep:
        return l10n.branchesAndLocationsTitle;
      case _teamsStep:
        return l10n.teamsSetupTitle;
      case _kycStep:
        return l10n.companyKycTitle;
      default:
        return l10n.reviewRegistrationTitle;
    }
  }

  Widget _buildCurrentStep(AppLocalizations l10n) {
    switch (_step) {
      case _companyStep:
        return _buildCompanyStep(l10n);
      case _authorizedStep:
        return _buildAuthorizedStep(l10n);
      case _servicesStep:
        return _buildServicesStep(l10n);
      case _branchesStep:
        return _buildBranchesStep(l10n);
      case _teamsStep:
        return _buildTeamsStep(l10n);
      case _kycStep:
        return _buildKycStep(l10n);
      case _reviewStep:
        return _buildReviewStep(l10n);
      default:
        return _buildSuccessStep(l10n);
    }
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

  // ---------------- Step 0: Company basic ----------------

  Widget _buildCompanyStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.companyBasicDetailsTitle,
          subtitle: l10n.companyBasicDetailsSubtitle,
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.registeredCompanyNameLabel,
          requiredMark: true,
          field: TextField(
            key: const Key('registeredCompanyNameField'),
            controller: _registeredNameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_registeredNameError != null) {
                setState(() => _registeredNameError = null);
              }
            },
            decoration: registrationInputDecoration(
              hint: l10n.registeredCompanyNameHint,
              errorText: _registeredNameError,
            ),
          ),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.businessDisplayNameLabel,
          optionalChip: l10n.optionalField,
          field: TextField(
            key: const Key('businessDisplayNameField'),
            controller: _displayNameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: registrationInputDecoration(
              hint: l10n.businessDisplayNameHint,
            ),
          ),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.businessTypeLabel,
          requiredMark: true,
          field: DropdownButtonFormField<BusinessType>(
            key: const Key('businessTypeDropdown'),
            initialValue: _businessType,
            isExpanded: true,
            items: BusinessType.values
                .map(
                  (type) => DropdownMenuItem<BusinessType>(
                    value: type,
                    child: Text(_businessTypeLabel(type, l10n)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _businessType = value);
            },
            decoration: registrationInputDecoration(),
          ),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.yearOfEstablishmentLabel,
          optionalChip: l10n.optionalField,
          field: TextField(
            key: const Key('yearOfEstablishmentField'),
            controller: _yearController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            onChanged: (_) {
              if (_yearError != null) setState(() => _yearError = null);
            },
            decoration: registrationInputDecoration(
              hint: l10n.yearOfEstablishmentHint,
              errorText: _yearError,
            ),
          ),
        ),
        const SizedBox(height: 14),
        RegistrationFieldLabel(label: l10n.companyLogoLabel),
        const SizedBox(height: 6),
        _buildLogoSection(l10n),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.websiteLabel,
          optionalChip: l10n.optionalField,
          field: TextField(
            key: const Key('websiteField'),
            controller: _websiteController,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_websiteError != null) setState(() => _websiteError = null);
            },
            decoration: registrationInputDecoration(
              hint: l10n.websiteHint,
              errorText: _websiteError,
            ),
          ),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.businessDescriptionLabel,
          optionalChip: l10n.optionalField,
          field: TextField(
            key: const Key('businessDescriptionField'),
            controller: _descriptionController,
            minLines: 3,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: registrationInputDecoration(
              hint: l10n.businessDescriptionHint,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoSection(AppLocalizations l10n) {
    final logo = _companyLogo;
    if (logo == null) {
      return OutlinedButton.icon(
        key: const Key('addLogoButton'),
        onPressed: _pickLogo,
        icon: const Icon(Icons.image_outlined, size: 18),
        label: Text(l10n.addLogoButton),
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fieldBorder),
      ),
      child: Row(
        children: [
          _MediaThumbnail(media: logo, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              logo.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
          ),
          TextButton(
            key: const Key('changeLogoButton'),
            onPressed: _pickLogo,
            child: Text(
              l10n.changeButton,
              style: const TextStyle(color: brandRed),
            ),
          ),
          IconButton(
            key: const Key('removeLogoButton'),
            onPressed: () => setState(() => _companyLogo = null),
            icon: const Icon(Icons.close, size: 18, color: muted),
            tooltip: l10n.removeButton,
          ),
        ],
      ),
    );
  }

  String _businessTypeLabel(BusinessType type, AppLocalizations l10n) {
    switch (type) {
      case BusinessType.proprietorship:
        return l10n.businessTypeProprietorship;
      case BusinessType.partnership:
        return l10n.businessTypePartnership;
      case BusinessType.llp:
        return l10n.businessTypeLlp;
      case BusinessType.privateLimited:
        return l10n.businessTypePrivateLimited;
      case BusinessType.publicLimited:
        return l10n.businessTypePublicLimited;
      case BusinessType.other:
        return l10n.businessTypeOther;
    }
  }

  // ---------------- Step 1: Authorized person ----------------

  Widget _buildAuthorizedStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.authorizedPersonTitle,
          subtitle: l10n.authorizedPersonSubtitle,
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.authorizedPersonFullNameLabel,
          requiredMark: true,
          field: TextField(
            key: const Key('authorizedPersonFullNameField'),
            controller: _authorizedNameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_authorizedNameError != null) {
                setState(() => _authorizedNameError = null);
              }
            },
            decoration: registrationInputDecoration(
              hint: l10n.authorizedPersonFullNameHint,
              errorText: _authorizedNameError,
            ),
          ),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.designationLabel,
          requiredMark: true,
          field: DropdownButtonFormField<AuthorizedPersonDesignation>(
            key: const Key('designationDropdown'),
            initialValue: _designation,
            isExpanded: true,
            items: AuthorizedPersonDesignation.values
                .map(
                  (d) => DropdownMenuItem<AuthorizedPersonDesignation>(
                    value: d,
                    child: Text(_designationLabel(d, l10n)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _designation = value);
            },
            decoration: registrationInputDecoration(),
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
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.alternateContactLabel,
          optionalChip: l10n.optionalField,
          field: TextField(
            key: const Key('alternateContactField'),
            controller: _alternateContactController,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_alternateContactError != null) {
                setState(() => _alternateContactError = null);
              }
            },
            decoration: registrationInputDecoration(
              hint: l10n.alternateContactHint,
              errorText: _alternateContactError,
            ),
          ),
        ),
      ],
    );
  }

  String _designationLabel(
    AuthorizedPersonDesignation d,
    AppLocalizations l10n,
  ) {
    switch (d) {
      case AuthorizedPersonDesignation.owner:
        return l10n.designationOwner;
      case AuthorizedPersonDesignation.director:
        return l10n.designationDirector;
      case AuthorizedPersonDesignation.partner:
        return l10n.designationPartner;
      case AuthorizedPersonDesignation.authorizedRepresentative:
        return l10n.designationAuthorizedRepresentative;
      case AuthorizedPersonDesignation.other:
        return l10n.designationOther;
    }
  }

  // ---------------- Step 2: Services ----------------

  Widget _buildServicesStep(AppLocalizations l10n) {
    final filtered = _filteredCategories;
    final localeCode = Localizations.localeOf(context).languageCode;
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
                    icon: const Icon(Icons.close, color: muted, size: 20),
                    onPressed: () {
                      _serviceSearchController.clear();
                      setState(() {});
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
          ...filtered.map(
            (category) => _buildCategoryCard(category, l10n, localeCode),
          ),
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in _selectedCategoryIds)
                if (_categoryById(id) != null)
                  InputChip(
                    key: Key('selectedCategory_$id'),
                    label: Text(_categoryName(id)),
                    onDeleted: () {
                      final category = _categoryById(id);
                      if (category != null) _toggleCategory(category);
                    },
                    deleteIcon: const Icon(Icons.close, size: 16),
                    backgroundColor: chipBackground,
                    side: const BorderSide(color: fieldBorder),
                  ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in _selectedSubcategoryIds)
                InputChip(
                  key: Key('selectedSubcategory_$id'),
                  label: Text(_subcategoryNameById(id)),
                  onDeleted: () => _removeSubcategorySelectionById(id),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: brandRed),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryCard(
    ServiceCategory category,
    AppLocalizations l10n,
    String localeCode,
  ) {
    final isExpanded = _expandedCategoryId == category.id;
    final isCategorySelected = _selectedCategoryIds.contains(category.id);
    final selectedCount = category.subcategories
        .where((item) => _selectedSubcategoryIds.contains(item.id))
        .length;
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
                              ? '${l10n.selectedCountLabel(selectedCount)} · ${l10n.subcategoryCountLabel(category.subcategories.length)}'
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
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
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

  void _removeSubcategorySelectionById(String id) {
    for (final category in _catalog) {
      final matches = category.subcategories.where((s) => s.id == id);
      if (matches.isNotEmpty) {
        _toggleSubcategory(category, matches.first);
        return;
      }
    }
    setState(() => _selectedSubcategoryIds.remove(id));
  }

  // ---------------- Step 3: Branches & coverage ----------------

  Widget _buildBranchesStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.branchesAndLocationsTitle,
          subtitle: l10n.branchesAndLocationsSubtitle,
        ),
        const SizedBox(height: 14),
        if (_branches.isEmpty)
          Text(
            l10n.branchesEmptyHint,
            style: const TextStyle(color: muted, height: 1.4),
          )
        else
          ..._branches.map((branch) => _buildBranchCard(branch, l10n)),
        if (_branchesError != null) ...[
          const SizedBox(height: 4),
          Text(
            _branchesError!,
            style: const TextStyle(color: brandRed, fontSize: 13, height: 1.35),
          ),
        ],
        const SizedBox(height: 12),
        if (!_showBranchForm)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('addBranchButton'),
              onPressed: () => _openBranchForm(),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addBranchButton),
              style: OutlinedButton.styleFrom(
                foregroundColor: brandRed,
                side: const BorderSide(color: brandRed),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        if (_showBranchForm) ...[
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
                  _editingBranchId == null
                      ? l10n.addBranchButton
                      : l10n.editBranchButton,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.branchNameLabel,
                  requiredMark: true,
                  field: TextField(
                    key: const Key('branchNameField'),
                    controller: _branchNameController,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_branchNameError != null) {
                        setState(() => _branchNameError = null);
                      }
                    },
                    decoration: registrationInputDecoration(
                      hint: l10n.branchNameHint,
                      errorText: _branchNameError,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.branchContactPersonLabel,
                  optionalChip: l10n.optionalField,
                  field: TextField(
                    key: const Key('branchContactPersonField'),
                    controller: _branchContactController,
                    textInputAction: TextInputAction.next,
                    decoration: registrationInputDecoration(
                      hint: l10n.branchContactPersonHint,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.branchPhoneLabel,
                  optionalChip: l10n.optionalField,
                  field: TextField(
                    key: const Key('branchPhoneField'),
                    controller: _branchPhoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_branchPhoneError != null) {
                        setState(() => _branchPhoneError = null);
                      }
                    },
                    decoration: registrationInputDecoration(
                      hint: l10n.branchPhoneHint,
                      errorText: _branchPhoneError,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.branchEmailLabel,
                  optionalChip: l10n.optionalField,
                  field: TextField(
                    key: const Key('branchEmailField'),
                    controller: _branchEmailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_branchEmailError != null) {
                        setState(() => _branchEmailError = null);
                      }
                    },
                    decoration: registrationInputDecoration(
                      hint: l10n.branchEmailHint,
                      errorText: _branchEmailError,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                PincodeLocationField(
                  key: _branchPinFieldKey,
                  keyPrefix: 'branch',
                  pincodeLookup: _pincodeLookup,
                  initialSnapshot: _branchPinLookup,
                  postOfficeError: _branchPinError,
                  onChanged: (snapshot) {
                    final resolvedPinChanged =
                        snapshot.isComplete &&
                        _branchResolvedPin != null &&
                        _branchResolvedPin != snapshot.pin;
                    if (snapshot.isComplete) {
                      _branchResolvedPin = snapshot.pin;
                    }
                    setState(() {
                      _branchPinLookup = snapshot;
                      if (!snapshot.isPinValid || snapshot.isComplete) {
                        _branchHouseError = null;
                        _branchStreetError = null;
                        _branchPinError = null;
                      }
                      if (snapshot.selectedPostOfficeIndex != null) {
                        _branchPinError = null;
                      }
                    });
                    if (resolvedPinChanged) {
                      _branchHouseController.clear();
                      _branchBuildingController.clear();
                      _branchStreetController.clear();
                      _branchLandmarkController.clear();
                    }
                  },
                ),
                if (_branchPinLookup.isComplete) ...[
                  const SizedBox(height: 14),
                  labeledRegistrationField(
                    label: l10n.houseNumberLabel,
                    requiredMark: true,
                    field: TextField(
                      key: const Key('branchHouseField'),
                      controller: _branchHouseController,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_branchHouseError != null) {
                          setState(() => _branchHouseError = null);
                        }
                      },
                      decoration: registrationInputDecoration(
                        hint: l10n.houseNumberHint,
                        errorText: _branchHouseError,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  labeledRegistrationField(
                    label: l10n.buildingLabel,
                    optionalChip: l10n.optionalField,
                    field: TextField(
                      key: const Key('branchBuildingField'),
                      controller: _branchBuildingController,
                      textInputAction: TextInputAction.next,
                      decoration: registrationInputDecoration(
                        hint: l10n.buildingHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  labeledRegistrationField(
                    label: l10n.streetLabel,
                    requiredMark: true,
                    field: TextField(
                      key: const Key('branchStreetField'),
                      controller: _branchStreetController,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_branchStreetError != null) {
                          setState(() => _branchStreetError = null);
                        }
                      },
                      decoration: registrationInputDecoration(
                        hint: l10n.streetHint,
                        errorText: _branchStreetError,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  labeledRegistrationField(
                    label: l10n.landmarkLabel,
                    optionalChip: l10n.optionalField,
                    field: TextField(
                      key: const Key('branchLandmarkField'),
                      controller: _branchLandmarkController,
                      textInputAction: TextInputAction.done,
                      decoration: registrationInputDecoration(
                        hint: l10n.landmarkHint,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Material(
                  color: Colors.transparent,
                  child: CheckboxListTile(
                    key: const Key('branchPrimaryCheckbox'),
                    value: _branchIsPrimary,
                    onChanged: (value) =>
                        setState(() => _branchIsPrimary = value ?? false),
                    title: Text(l10n.primaryBranchLabel),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('cancelBranchButton'),
                        onPressed: _closeBranchForm,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ink,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(l10n.cancelOption),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        key: const Key('saveBranchButton'),
                        onPressed: _saveBranch,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(l10n.saveAddress),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 26),
        RegistrationSectionHeader(
          title: l10n.coverageAreasTitle,
          subtitle: l10n.coverageAreasSubtitle,
        ),
        const SizedBox(height: 10),
        if (_coverageAreas.isEmpty)
          Text(
            l10n.coverageEmptyHint,
            style: const TextStyle(color: muted, height: 1.4),
          )
        else
          ..._coverageAreas.map(
            (area) => Padding(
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
                        area.display,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: ink,
                          height: 1.3,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Key(
                        'coverageRemove_${_coverageAreas.indexOf(area)}',
                      ),
                      onPressed: () {
                        setState(() {
                          _coverageAreas.remove(area);
                          if (_coverageAreas.isEmpty) {
                            _coverageError = _l10n.coverageRequiredError;
                          }
                        });
                      },
                      icon: const Icon(Icons.close, size: 18, color: muted),
                      tooltip: l10n.removeButton,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_coverageError != null) ...[
          const SizedBox(height: 4),
          Text(
            _coverageError!,
            style: const TextStyle(color: brandRed, fontSize: 13, height: 1.35),
          ),
        ],
        const SizedBox(height: 12),
        if (!_showCoverageForm)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('toggleCoverageFormButton'),
              onPressed: () =>
                  setState(() => _showCoverageForm = !_showCoverageForm),
              icon: Icon(_showCoverageForm ? Icons.close : Icons.add, size: 18),
              label: Text(
                _showCoverageForm
                    ? _l10n.cancelOption
                    : l10n.addAnotherCoverage,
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
                  pincodeLookup: _pincodeLookup,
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

  Widget _buildBranchCard(CompanyBranch branch, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: branch.isPrimary ? brandRed : fieldBorder,
            width: branch.isPrimary ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    branch.name.isEmpty ? l10n.branchNameLabel : branch.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ),
                if (branch.isPrimary)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: brandRed.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      l10n.primaryBranchLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: brandRed,
                      ),
                    ),
                  ),
              ],
            ),
            if (branch.address != null) ...[
              const SizedBox(height: 4),
              Text(
                branch.address!.display,
                style: const TextStyle(
                  color: muted,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: [
                TextButton(
                  key: Key('editBranch_${branch.id}'),
                  onPressed: () => _openBranchForm(existing: branch),
                  child: Text(
                    l10n.editRegistration,
                    style: const TextStyle(color: brandRed),
                  ),
                ),
                TextButton(
                  key: Key('removeBranch_${branch.id}'),
                  onPressed: () => _removeBranch(branch.id),
                  child: Text(
                    l10n.removeButton,
                    style: const TextStyle(color: muted),
                  ),
                ),
                if (!branch.isPrimary)
                  TextButton(
                    key: Key('primaryBranch_${branch.id}'),
                    onPressed: () => _setPrimaryBranch(branch.id),
                    child: Text(
                      l10n.primaryBranchLabel,
                      style: const TextStyle(color: brandRed),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Step 4: Teams ----------------

  Widget _buildTeamsStep(AppLocalizations l10n) {
    final specializationOptions = _selectedSubcategoryIds.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.teamsSetupTitle,
          subtitle: l10n.teamsSetupSubtitle,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.teamsOptionalNote,
          style: const TextStyle(color: muted, fontSize: 12.5, height: 1.35),
        ),
        const SizedBox(height: 14),
        if (_teams.isEmpty)
          Text(
            l10n.teamsEmptyHint,
            style: const TextStyle(color: muted, height: 1.4),
          )
        else
          ..._teams.map((team) => _buildTeamCard(team, l10n)),
        const SizedBox(height: 12),
        if (!_showTeamForm)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('addTeamButton'),
              onPressed: () => _openTeamForm(),
              icon: const Icon(Icons.group_add_outlined, size: 18),
              label: Text(l10n.addTeamButton),
              style: OutlinedButton.styleFrom(
                foregroundColor: brandRed,
                side: const BorderSide(color: brandRed),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        if (_showTeamForm) ...[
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
                  _editingTeamId == null
                      ? l10n.addTeamButton
                      : l10n.editTeamButton,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.teamNameLabel,
                  requiredMark: true,
                  field: TextField(
                    key: const Key('teamNameField'),
                    controller: _teamNameController,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_teamNameError != null) {
                        setState(() => _teamNameError = null);
                      }
                    },
                    decoration: registrationInputDecoration(
                      hint: l10n.teamNameHint,
                      errorText: _teamNameError,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.teamSpecializationsLabel,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 6),
                if (specializationOptions.isEmpty)
                  Text(
                    l10n.teamSpecializationsHint,
                    style: const TextStyle(color: muted, fontSize: 12.5),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final id in specializationOptions)
                        FilterChip(
                          key: Key('teamSpec_$id'),
                          label: Text(_subcategoryNameById(id)),
                          selected: _teamSpecializationIds.contains(id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _teamSpecializationIds.add(id);
                              } else {
                                _teamSpecializationIds.remove(id);
                              }
                            });
                          },
                          selectedColor: brandRed.withValues(alpha: 0.14),
                          checkmarkColor: brandRed,
                          side: BorderSide(
                            color: _teamSpecializationIds.contains(id)
                                ? brandRed
                                : fieldBorder,
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.teamLeaderNameLabel,
                  optionalChip: l10n.optionalField,
                  field: TextField(
                    key: const Key('teamLeaderNameField'),
                    controller: _teamLeaderNameController,
                    textInputAction: TextInputAction.next,
                    decoration: registrationInputDecoration(
                      hint: l10n.teamLeaderNameHint,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.teamLeaderPhoneLabel,
                  optionalChip: l10n.optionalField,
                  field: TextField(
                    key: const Key('teamLeaderPhoneField'),
                    controller: _teamLeaderPhoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_teamLeaderPhoneError != null) {
                        setState(() => _teamLeaderPhoneError = null);
                      }
                    },
                    decoration: registrationInputDecoration(
                      hint: l10n.teamLeaderPhoneHint,
                      errorText: _teamLeaderPhoneError,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.teamLeaderEmailLabel,
                  optionalChip: l10n.optionalField,
                  field: TextField(
                    key: const Key('teamLeaderEmailField'),
                    controller: _teamLeaderEmailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_teamLeaderEmailError != null) {
                        setState(() => _teamLeaderEmailError = null);
                      }
                    },
                    decoration: registrationInputDecoration(
                      hint: l10n.teamLeaderEmailHint,
                      errorText: _teamLeaderEmailError,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (_branches.isNotEmpty)
                  labeledRegistrationField(
                    label: l10n.teamBranchLabel,
                    optionalChip: l10n.optionalField,
                    field: DropdownButtonFormField<String?>(
                      key: const Key('teamBranchDropdown'),
                      initialValue: _selectedTeamBranchId,
                      isExpanded: true,
                      items: <DropdownMenuItem<String?>>[
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.notApplicableLabel),
                        ),
                        ..._branches.map(
                          (b) => DropdownMenuItem<String?>(
                            value: b.id,
                            child: Text(
                              b.name.isEmpty ? b.id : b.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _selectedTeamBranchId = value),
                      decoration: registrationInputDecoration(),
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('cancelTeamButton'),
                        onPressed: _closeTeamForm,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ink,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(l10n.cancelOption),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        key: const Key('saveTeamButton'),
                        onPressed: _saveTeam,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(l10n.saveAddress),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTeamCard(CompanyTeam team, AppLocalizations l10n) {
    final branch = _branches.firstWhere(
      (b) => b.id == team.branchId,
      orElse: () => const CompanyBranch(id: ''),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fieldBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    team.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ),
                IconButton(
                  key: Key('editTeam_${team.id}'),
                  onPressed: () => _openTeamForm(existing: team),
                  icon: const Icon(Icons.edit_outlined, size: 18, color: muted),
                  tooltip: l10n.editRegistration,
                ),
                IconButton(
                  key: Key('removeTeam_${team.id}'),
                  onPressed: () => _removeTeam(team.id),
                  icon: const Icon(Icons.close, size: 18, color: muted),
                  tooltip: l10n.removeButton,
                ),
              ],
            ),
            if (team.specializationIds.isNotEmpty) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final id in team.specializationIds)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: chipBackground,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _subcategoryNameById(id),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            if (team.leaderName.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${l10n.teamLeaderNameLabel}: ${team.leaderName}',
                style: const TextStyle(color: muted, fontSize: 12.5),
              ),
            ],
            if (team.branchId != null && branch.id.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                '${l10n.teamBranchLabel}: ${branch.name.isEmpty ? branch.id : branch.name}',
                style: const TextStyle(color: muted, fontSize: 12.5),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------- Step 5: KYC ----------------

  Widget _buildKycStep(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationSectionHeader(
          title: l10n.companyKycTitle,
          subtitle: l10n.companyKycSubtitle,
        ),
        const SizedBox(height: 14),
        _buildKycStatusBanner(l10n),
        const SizedBox(height: 16),
        labeledRegistrationField(
          label: l10n.companyPanLabel,
          requiredMark: true,
          field: TextField(
            key: const Key('companyPanField'),
            controller: _companyPanController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 10,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[UpperCaseTextFormatter()],
            onChanged: (_) {
              if (_companyPanError != null) {
                setState(() => _companyPanError = null);
              }
            },
            decoration: registrationInputDecoration(
              hint: l10n.companyPanHint,
              errorText: _companyPanError,
              hideCounter: true,
            ),
          ),
        ),
        const SizedBox(height: 14),
        labeledRegistrationField(
          label: l10n.gstinLabel,
          optionalChip: l10n.optionalField,
          field: TextField(
            key: const Key('gstinField'),
            controller: _gstinController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 15,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[UpperCaseTextFormatter()],
            onChanged: (_) {
              if (_gstinError != null) setState(() => _gstinError = null);
            },
            decoration: registrationInputDecoration(
              hint: l10n.gstinHint,
              errorText: _gstinError,
              hideCounter: true,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildDocumentPicker(
          l10n: l10n,
          label: l10n.companyRegistrationCertLabel,
          requiredMark: true,
          type: CompanyKycDocumentType.registrationCertificate,
          pickKeyPrefix: 'registrationCert',
        ),
        const SizedBox(height: 16),
        _buildDocumentPicker(
          l10n: l10n,
          label: l10n.authorizedPersonIdLabel,
          requiredMark: true,
          type: CompanyKycDocumentType.authorizedPersonId,
          pickKeyPrefix: 'authorizedPersonId',
        ),
        const SizedBox(height: 16),
        _buildDocumentPicker(
          l10n: l10n,
          label: l10n.businessAddressProofLabel,
          requiredMark: true,
          type: CompanyKycDocumentType.businessAddressProof,
          pickKeyPrefix: 'businessAddressProof',
        ),
        const SizedBox(height: 16),
        _buildDocumentPicker(
          l10n: l10n,
          label: l10n.companyPanLabel,
          requiredMark: false,
          type: CompanyKycDocumentType.companyPan,
          pickKeyPrefix: 'companyPanDoc',
        ),
        const SizedBox(height: 16),
        _buildDocumentPicker(
          l10n: l10n,
          label: l10n.otherDocumentLabel,
          requiredMark: false,
          type: CompanyKycDocumentType.other,
          pickKeyPrefix: 'otherDocument',
        ),
        if (_kycDocsError != null) ...[
          const SizedBox(height: 12),
          Text(
            _kycDocsError!,
            style: const TextStyle(color: brandRed, fontSize: 13, height: 1.35),
          ),
        ],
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
                    _CompanyKycStatusChip(
                      status: CompanyKycStatus.pending,
                      l10n: l10n,
                    ),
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
    required CompanyKycDocumentType type,
    required String pickKeyPrefix,
  }) {
    final hasDocument = _kycDocuments.any((d) => d.type == type);
    final realDoc = hasDocument
        ? _kycDocuments.firstWhere((d) => d.type == type)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegistrationFieldLabel(label: label, requiredMark: requiredMark),
        const SizedBox(height: 6),
        if (realDoc == null)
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
                      onTap: () => _pickKycDocument(type),
                    ),
                    _SourceButton(
                      key: Key('${pickKeyPrefix}GalleryButton'),
                      icon: Icons.photo_library_outlined,
                      label: l10n.galleryOption,
                      onTap: () => _pickKycDocument(type),
                    ),
                    _SourceButton(
                      key: Key('${pickKeyPrefix}FileButton'),
                      icon: Icons.folder_open_outlined,
                      label: l10n.fileOption,
                      onTap: () => _pickKycDocument(type),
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
                _MediaThumbnail(media: realDoc.media, size: 48),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    realDoc.fileName,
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
                  onPressed: () => _pickKycDocument(type),
                  child: Text(
                    l10n.changeButton,
                    style: const TextStyle(color: brandRed),
                  ),
                ),
                IconButton(
                  key: Key('${pickKeyPrefix}RemoveButton'),
                  onPressed: () => _removeKycDocument(type),
                  icon: const Icon(Icons.close, size: 18, color: muted),
                  tooltip: l10n.removeButton,
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ---------------- Step 6: Review ----------------

  Widget _buildReviewStep(AppLocalizations l10n) {
    final data = _currentData();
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
          title: l10n.companyBasicDetailsTitle,
          step: _companyStep,
          onEdit: _goToStep,
          children: [
            RegistrationReviewRow(
              label: l10n.registeredCompanyNameLabel,
              value: data.company.registeredName,
            ),
            if (data.company.displayName.isNotEmpty)
              RegistrationReviewRow(
                label: l10n.businessDisplayNameLabel,
                value: data.company.displayName,
              ),
            RegistrationReviewRow(
              label: l10n.businessTypeLabel,
              value: _businessTypeLabel(data.company.businessType, l10n),
            ),
            if (data.company.yearOfEstablishment != null)
              RegistrationReviewRow(
                label: l10n.yearOfEstablishmentLabel,
                value: data.company.yearOfEstablishment.toString(),
              ),
            if (data.company.website.isNotEmpty)
              RegistrationReviewRow(
                label: l10n.websiteLabel,
                value: data.company.website,
              ),
            RegistrationReviewRow(
              label: l10n.companyLogoLabel,
              value: data.company.logo?.name ?? l10n.notAddedLabel,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.authorizedPersonTitle,
          step: _authorizedStep,
          onEdit: _goToStep,
          children: [
            RegistrationReviewRow(
              label: l10n.authorizedPersonFullNameLabel,
              value: data.authorizedPerson.fullName,
            ),
            RegistrationReviewRow(
              label: l10n.designationLabel,
              value: _designationLabel(data.authorizedPerson.designation, l10n),
            ),
            if (data.authorizedPerson.verifiedMobile != null)
              RegistrationReviewRow(
                label: l10n.verifiedMobileLabel,
                value: data.authorizedPerson.verifiedMobile!,
              ),
            if (data.authorizedPerson.verifiedEmail != null)
              RegistrationReviewRow(
                label: l10n.verifiedEmailLabel,
                value: data.authorizedPerson.verifiedEmail!,
              ),
            if (data.authorizedPerson.alternateContact.isNotEmpty)
              RegistrationReviewRow(
                label: l10n.alternateContactLabel,
                value: data.authorizedPerson.alternateContact,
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
              value: data.selectedCategoryIds.map(_categoryName).join(', '),
            ),
            RegistrationReviewRow(
              label: l10n.subcategoriesLabel,
              value: data.selectedSubcategoryIds
                  .map(_subcategoryNameById)
                  .join(', '),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.branchesAndLocationsTitle,
          step: _branchesStep,
          onEdit: _goToStep,
          children: [
            for (final branch in data.branches) ...[
              RegistrationReviewRow(
                label: branch.isPrimary
                    ? '${l10n.branchNameLabel} (${l10n.primaryBranchLabel})'
                    : l10n.branchNameLabel,
                value: branch.name.isEmpty ? branch.id : branch.name,
              ),
              if (branch.address != null)
                RegistrationReviewRow(
                  label: l10n.workAddressLabel,
                  value: branch.address!.display,
                ),
            ],
            RegistrationReviewRow(
              label: l10n.coverageAreasTitle,
              value: data.coverageAreas.isEmpty
                  ? l10n.notAddedLabel
                  : data.coverageAreas.map((a) => a.display).join('\n'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.teamsSetupTitle,
          step: _teamsStep,
          onEdit: _goToStep,
          children: [
            if (data.teams.isEmpty)
              RegistrationReviewRow(
                label: l10n.teamsSetupTitle,
                value: l10n.notAddedLabel,
              )
            else
              for (final team in data.teams)
                RegistrationReviewRow(
                  label: team.name,
                  value: team.specializationIds.isEmpty
                      ? l10n.notAddedLabel
                      : team.specializationIds
                            .map(_subcategoryNameById)
                            .join(', '),
                ),
          ],
        ),
        const SizedBox(height: 14),
        _ReviewSection(
          title: l10n.companyKycTitle,
          step: _kycStep,
          onEdit: _goToStep,
          children: [
            RegistrationReviewRow(
              label: l10n.companyPanLabel,
              value: data.kyc.companyPan,
            ),
            RegistrationReviewRow(
              label: l10n.gstinLabel,
              value: data.kyc.gstin.isEmpty
                  ? l10n.notApplicableLabel
                  : data.kyc.gstin,
            ),
            for (final type in CompanyKycDocumentType.values)
              if (data.kyc.documentOfType(type) != null)
                RegistrationReviewRow(
                  label: _kycDocumentLabel(type, l10n),
                  value: data.kyc.documentOfType(type)!.fileName,
                ),
            RegistrationReviewRow(
              label: l10n.kycStatusLabel,
              value: _companyKycStatusLabel(data.kycStatus, l10n),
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

  String _companyKycStatusLabel(
    CompanyKycStatus status,
    AppLocalizations l10n,
  ) {
    switch (status) {
      case CompanyKycStatus.verified:
        return l10n.kycStatusVerified;
      case CompanyKycStatus.rejected:
        return l10n.kycStatusRejected;
      case CompanyKycStatus.pending:
        return l10n.kycStatusPending;
    }
  }

  String _kycDocumentLabel(CompanyKycDocumentType type, AppLocalizations l10n) {
    switch (type) {
      case CompanyKycDocumentType.companyPan:
        return l10n.companyPanLabel;
      case CompanyKycDocumentType.gstCertificate:
        return l10n.gstCertificateLabel;
      case CompanyKycDocumentType.registrationCertificate:
        return l10n.companyRegistrationCertLabel;
      case CompanyKycDocumentType.authorizedPersonId:
        return l10n.authorizedPersonIdLabel;
      case CompanyKycDocumentType.businessAddressProof:
        return l10n.businessAddressProofLabel;
      case CompanyKycDocumentType.other:
        return l10n.otherDocumentLabel;
    }
  }

  // ---------------- Step 7: Success ----------------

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
        SizedBox(
          width: double.infinity,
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
        const SizedBox(height: 8),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared small widgets
// ---------------------------------------------------------------------------

class _StepDot extends StatelessWidget {
  const _StepDot({required this.number, required this.state});

  final int number;
  final _StepDotState state;

  @override
  Widget build(BuildContext context) {
    final isDone = state == _StepDotState.done;
    final isCurrent = state == _StepDotState.current;
    final color = isDone || isCurrent ? brandRed : fieldBorder;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? brandRed : Colors.white,
        border: Border.all(color: color, width: 1.6),
      ),
      alignment: Alignment.center,
      child: isDone
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : Text(
              '$number',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isCurrent ? brandRed : muted,
              ),
            ),
    );
  }
}

enum _StepDotState { done, current, todo }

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
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: brandRed.withValues(alpha: 0.14),
      checkmarkColor: brandRed,
      side: BorderSide(color: selected ? brandRed : fieldBorder),
      labelStyle: TextStyle(
        color: selected ? brandRed : ink,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 13,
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

class _CompanyKycStatusChip extends StatelessWidget {
  const _CompanyKycStatusChip({required this.status, required this.l10n});

  final CompanyKycStatus status;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: brandRed.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _label(status, l10n),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: brandRed,
        ),
      ),
    );
  }

  String _label(CompanyKycStatus status, AppLocalizations l10n) {
    switch (status) {
      case CompanyKycStatus.verified:
        return l10n.kycStatusVerified;
      case CompanyKycStatus.rejected:
        return l10n.kycStatusRejected;
      case CompanyKycStatus.pending:
        return l10n.kycStatusPending;
    }
  }
}

/// Uppercases PAN/GSTIN input while typing.
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
