import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sabsudhrega_frontend/features/auth/data/postal_pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/pincode_lookup_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/registration_form_widgets.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

/// Immutable snapshot of [PincodeLocationField].
///
/// Screens keep the latest snapshot so they can gate their address forms,
/// validate on Continue and restore the field after navigating between
/// registration steps.
class PincodeLookupSnapshot {
  const PincodeLookupSnapshot({
    this.pin = '',
    this.isLookingUp = false,
    this.isComplete = false,
    this.errorStatus,
    this.postOffices = const <PincodePostOffice>[],
    this.selectedPostOfficeIndex,
    this.state = '',
    this.district = '',
    this.area = '',
  });

  /// The 6-digit PIN code currently entered (may be incomplete).
  final String pin;

  /// True while a lookup request is in flight.
  final bool isLookingUp;

  /// True once the PIN resolved to a state/district/post office list.
  final bool isComplete;

  /// Failure status of the most recent lookup, if any.
  final PincodeLookupStatus? errorStatus;

  /// All post offices returned for [pin].
  final List<PincodePostOffice> postOffices;

  /// Selected post office index when several were returned.
  final int? selectedPostOfficeIndex;

  final String state;
  final String district;
  final String area;

  bool get isRetryablePinError =>
      errorStatus == PincodeLookupStatus.networkFailure ||
      errorStatus == PincodeLookupStatus.apiFailure;

  bool get hasMultiplePostOffices => postOffices.length > 1;

  bool get isPinValid => pin.length == 6;
}

enum _PinLookupPhase { idle, loading, success }

/// Reusable PIN code lookup field: entering 6 digits resolves State,
/// District and Post Office / Area through the injectable
/// [PincodeLookupRepository] (India Post API by default).
///
/// The widget owns its lookup bookkeeping and reports every change through
/// [onChanged]. A [GlobalKey]<[PincodeLocationFieldState]> can be used to
/// call [PincodeLocationFieldState.clear] (for example after an address has
/// been saved), and [initialSnapshot] restores previous state when a screen
/// rebuilds the widget (for example when returning to a wizard step).
class PincodeLocationField extends StatefulWidget {
  const PincodeLocationField({
    super.key,
    this.pincodeLookup,
    this.initialSnapshot = const PincodeLookupSnapshot(),
    this.postOfficeError,
    this.keyPrefix = '',
    required this.onChanged,
  });

  /// Injectable PIN code lookup service. When null, the public India Post
  /// PIN code API implementation is used.
  final PincodeLookupRepository? pincodeLookup;

  /// State to adopt when the widget is (re)created.
  final PincodeLookupSnapshot initialSnapshot;

  /// Validation error for the Post Office / Area dropdown, set by the owning
  /// screen when the form is submitted.
  final String? postOfficeError;

  /// Prefix for the widget keys, so a screen can host more than one lookup
  /// field (work location + coverage area) without key collisions.
  final String keyPrefix;

  /// Called after every lookup-state change with the latest snapshot.
  final ValueChanged<PincodeLookupSnapshot> onChanged;

  @override
  State<PincodeLocationField> createState() => PincodeLocationFieldState();
}

class PincodeLocationFieldState extends State<PincodeLocationField> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _postOfficeController = TextEditingController();

  late final PincodeLookupRepository _pincodeLookup;
  late final bool _ownsLookup;

  _PinLookupPhase _phase = _PinLookupPhase.idle;
  PincodeLookupStatus? _errorStatus;
  bool _isLookingUp = false;
  int _lookupRequestId = 0;
  String? _resolvedPin;
  List<PincodePostOffice> _postOffices = const <PincodePostOffice>[];
  int? _selectedPostOfficeIndex;

  @override
  void initState() {
    super.initState();
    _ownsLookup = widget.pincodeLookup == null;
    _pincodeLookup = widget.pincodeLookup ?? PostalPincodeLookupRepository();
    _restore(widget.initialSnapshot);
  }

  @override
  void dispose() {
    if (_ownsLookup) {
      _pincodeLookup.close();
    }
    _pinController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _postOfficeController.dispose();
    super.dispose();
  }

  /// Adopts a previously reported snapshot without duplicating a completed
  /// lookup request. An unfinished 6-digit PIN is looked up again once the
  /// first frame has been rendered.
  void _restore(PincodeLookupSnapshot snapshot) {
    if (snapshot.pin.isEmpty) {
      return;
    }
    _pinController.text = snapshot.pin;
    _stateController.text = snapshot.state;
    _districtController.text = snapshot.district;
    _postOfficeController.text = snapshot.area;
    _postOffices = snapshot.postOffices;
    _selectedPostOfficeIndex = snapshot.selectedPostOfficeIndex;
    _isLookingUp = false;

    if (snapshot.isComplete) {
      _phase = _PinLookupPhase.success;
      _resolvedPin = snapshot.pin;
      _errorStatus = null;
      return;
    }

    _phase = _PinLookupPhase.idle;
    _errorStatus = snapshot.errorStatus;
    if (snapshot.isPinValid && snapshot.errorStatus == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _lookupPincode(snapshot.pin);
        }
      });
    }
  }

  /// Adopts a snapshot held by the owning screen (for example after a
  /// Continue Later draft is restored) and re-reports it through
  /// [onChanged]. A completed snapshot is applied as-is; an unfinished
  /// 6-digit PIN is looked up again once the first frame renders.
  void adopt(PincodeLookupSnapshot snapshot) {
    if (!mounted) {
      return;
    }
    setState(() {
      _restore(snapshot);
    });
    _emit();
  }

  PincodeLookupSnapshot _snapshot() {
    return PincodeLookupSnapshot(
      pin: _pinController.text.trim(),
      isLookingUp: _isLookingUp,
      isComplete: _phase == _PinLookupPhase.success,
      errorStatus: _errorStatus,
      postOffices: _postOffices,
      selectedPostOfficeIndex: _selectedPostOfficeIndex,
      state: _stateController.text.trim(),
      district: _districtController.text.trim(),
      area: _postOfficeController.text.trim(),
    );
  }

  void _emit() {
    widget.onChanged(_snapshot());
  }

  /// Validates the PIN when the owning screen submits its form: an
  /// incomplete PIN is flagged inline so the user sees the same error the
  /// customer registration flow shows. Returns true when the PIN resolved
  /// successfully and no post office is still missing.
  bool validate() {
    if (_isLookingUp) {
      return false;
    }
    final pin = _pinController.text.trim();
    if (pin.length != 6) {
      setState(() {
        _errorStatus = PincodeLookupStatus.invalidPin;
      });
      _emit();
      return false;
    }
    if (_phase != _PinLookupPhase.success) {
      if (_errorStatus == null) {
        setState(() {
          _errorStatus = PincodeLookupStatus.notFound;
        });
        _emit();
      }
      return false;
    }
    return true;
  }

  /// Clears the PIN code and every value resolved from it.
  void clear() {
    _lookupRequestId++;
    setState(() {
      _phase = _PinLookupPhase.idle;
      _errorStatus = null;
      _isLookingUp = false;
      _postOffices = const <PincodePostOffice>[];
      _selectedPostOfficeIndex = null;
      _resolvedPin = null;
      _pinController.clear();
      _stateController.clear();
      _districtController.clear();
      _postOfficeController.clear();
    });
    _emit();
  }

  void _onPinChanged(String value) {
    final pin = value.trim();
    if (pin.length < 6) {
      _resetLookupState();
      return;
    }
    if (pin.length == 6) {
      _lookupPincode(pin);
    }
  }

  void _resetLookupState() {
    _lookupRequestId++;
    setState(() {
      _phase = _PinLookupPhase.idle;
      _errorStatus = null;
      _isLookingUp = false;
      _postOffices = const <PincodePostOffice>[];
      _selectedPostOfficeIndex = null;
      _stateController.clear();
      _districtController.clear();
      _postOfficeController.clear();
    });
    _emit();
  }

  Future<void> _lookupPincode(String rawPin) async {
    final pin = rawPin.trim();
    if (pin.length != 6) {
      return;
    }
    // Never start a second request while one is already running.
    if (_isLookingUp) {
      return;
    }
    if (_phase == _PinLookupPhase.success && _resolvedPin == pin) {
      return;
    }

    final requestId = ++_lookupRequestId;
    setState(() {
      _isLookingUp = true;
      _phase = _PinLookupPhase.loading;
      _errorStatus = null;
    });

    PincodeLookupResult result;
    try {
      result = await _pincodeLookup.lookup(pin);
    } catch (_) {
      result = const PincodeLookupResult.failure(
        PincodeLookupStatus.apiFailure,
      );
    }

    if (!mounted || requestId != _lookupRequestId) {
      return;
    }
    if (_pinController.text.trim() != pin) {
      return;
    }

    setState(() {
      _isLookingUp = false;
      if (result.isSuccess) {
        _phase = _PinLookupPhase.success;
        _resolvedPin = pin;
        _postOffices = result.postOffices;
        _errorStatus = null;
        _applyPostOffice(
          _postOffices.length == 1 ? 0 : null,
          state: result.state,
          district: result.district,
        );
      } else {
        _phase = _PinLookupPhase.idle;
        _errorStatus = result.status;
        _postOffices = const <PincodePostOffice>[];
        _selectedPostOfficeIndex = null;
        _stateController.clear();
        _districtController.clear();
        _postOfficeController.clear();
      }
    });
    _emit();
  }

  void _retryPinLookup() {
    _lookupPincode(_pinController.text.trim());
  }

  void _applyPostOffice(int? index, {String? state, String? district}) {
    _selectedPostOfficeIndex = index;
    if (index == null) {
      _postOfficeController.clear();
      _stateController.text = state ?? '';
      _districtController.text = district ?? '';
      return;
    }
    final office = _postOffices[index];
    _postOfficeController.text = office.name;
    _stateController.text = office.state.isNotEmpty
        ? office.state
        : (state ?? '');
    _districtController.text = office.district.isNotEmpty
        ? office.district
        : (district ?? '');
  }

  void _onPostOfficeSelected(int? index) {
    if (index == null) {
      return;
    }
    setState(() {
      _applyPostOffice(index);
    });
    _emit();
  }

  String? _pinErrorText(AppLocalizations l10n) {
    switch (_errorStatus) {
      case PincodeLookupStatus.invalidPin:
        return l10n.pincodeInvalidError;
      case PincodeLookupStatus.notFound:
        return l10n.pincodeNotFoundError;
      case PincodeLookupStatus.networkFailure:
        return l10n.pincodeNetworkError;
      case PincodeLookupStatus.apiFailure:
        return l10n.pincodeApiError;
      case PincodeLookupStatus.success:
      case null:
        return null;
    }
  }

  Widget? _pinSuffixIcon() {
    if (_phase == _PinLookupPhase.loading) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: brandRed),
        ),
      );
    }
    if (_errorStatus != null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Icon(Icons.error_outline, color: Colors.red, size: 20),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(12),
      child: Icon(Icons.pin_drop_outlined, color: muted, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRetryable =
        _errorStatus == PincodeLookupStatus.networkFailure ||
        _errorStatus == PincodeLookupStatus.apiFailure;
    final isComplete = _phase == _PinLookupPhase.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        labeledRegistrationField(
          label: l10n.pincodeInputLabel,
          requiredMark: true,
          field: TextField(
            key: Key('${widget.keyPrefix}pincodeField'),
            controller: _pinController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: _onPinChanged,
            decoration: registrationInputDecoration(
              errorText: _pinErrorText(l10n),
              suffixIcon: _pinSuffixIcon(),
              hideCounter: true,
            ),
          ),
        ),
        if (isRetryable) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _retryPinLookup,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.retryButton),
              style: TextButton.styleFrom(
                foregroundColor: brandRed,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
          ),
        ],
        if (isComplete) ...[
          const SizedBox(height: 16),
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
                  l10n.locationDetailsLabel,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.autoFilledFromPincode,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: muted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.stateLabel,
                  field: TextField(
                    key: Key('${widget.keyPrefix}stateField'),
                    controller: _stateController,
                    readOnly: true,
                    decoration: registrationInputDecoration(
                      suffixIcon: const Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                labeledRegistrationField(
                  label: l10n.districtLabel,
                  field: TextField(
                    key: Key('${widget.keyPrefix}districtField'),
                    controller: _districtController,
                    readOnly: true,
                    decoration: registrationInputDecoration(
                      suffixIcon: const Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (_postOffices.length > 1)
                  labeledRegistrationField(
                    label: l10n.postOfficeLabel,
                    requiredMark: true,
                    field: DropdownButtonFormField<int>(
                      key: Key('${widget.keyPrefix}postOfficeDropdown'),
                      initialValue: _selectedPostOfficeIndex,
                      isExpanded: true,
                      hint: Text(
                        l10n.selectPostOfficeHint,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14.5,
                        ),
                      ),
                      items: _postOffices
                          .asMap()
                          .entries
                          .map(
                            (entry) => DropdownMenuItem<int>(
                              key: Key(
                                '${widget.keyPrefix}postOfficeOption_${entry.key}',
                              ),
                              value: entry.key,
                              child: Text(
                                entry.value.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _onPostOfficeSelected,
                      decoration: registrationInputDecoration(
                        errorText: widget.postOfficeError,
                      ),
                    ),
                  )
                else
                  labeledRegistrationField(
                    label: l10n.postOfficeLabel,
                    field: TextField(
                      key: Key('${widget.keyPrefix}postOfficeField'),
                      controller: _postOfficeController,
                      readOnly: true,
                      decoration: registrationInputDecoration(
                        suffixIcon: const Icon(
                          Icons.lock_outline,
                          size: 18,
                          color: muted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
