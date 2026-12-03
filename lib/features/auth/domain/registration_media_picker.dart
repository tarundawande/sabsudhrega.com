import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// A photo or document selected by the user, ready to be previewed in the
/// UI and later uploaded to the Sabsudhrega backend.
class PickedMedia {
  const PickedMedia({
    required this.name,
    required this.bytes,
    this.mimeType,
    this.filePath,
  });

  /// Original file name (for example `profile.jpg` or `aadhaar.pdf`).
  final String name;

  /// Raw file contents.
  final Uint8List bytes;

  /// Best-effort MIME type, when known.
  final String? mimeType;

  /// Platform path, when the picker provides one.
  final String? filePath;

  int get sizeBytes => bytes.length;

  bool get looksLikeImage {
    final type = mimeType?.toLowerCase() ?? '';
    if (type.startsWith('image/')) {
      return true;
    }
    final lowerName = name.toLowerCase();
    return lowerName.endsWith('.jpg') ||
        lowerName.endsWith('.jpeg') ||
        lowerName.endsWith('.png') ||
        lowerName.endsWith('.webp') ||
        lowerName.endsWith('.heic');
  }
}

/// Where a photo should be captured from.
enum PhotoSource { camera, gallery }

/// Selects profile photos and KYC documents.
///
/// The device implementation uses the `image_picker` and `file_picker`
/// plugins; tests (and a future backend upload flow) inject their own
/// implementation so no screen has to know how files are picked.
abstract class RegistrationMediaPicker {
  /// Captures or selects a photo. Returns `null` when the user cancels or
  /// the platform cannot provide the file.
  Future<PickedMedia?> pickPhoto({required PhotoSource source});

  /// Selects a document (image or file) for KYC verification.
  Future<PickedMedia?> pickDocument();

  void close() {}
}

/// [RegistrationMediaPicker] backed by the device camera, photo library and
/// file browser through `image_picker` / `file_picker`.
class DeviceRegistrationMediaPicker implements RegistrationMediaPicker {
  DeviceRegistrationMediaPicker({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  @override
  Future<PickedMedia?> pickPhoto({required PhotoSource source}) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked == null) {
        return null;
      }
      final bytes = await picked.readAsBytes();
      return PickedMedia(
        name: picked.name,
        bytes: bytes,
        mimeType: 'image/jpeg',
        filePath: picked.path,
      );
    } catch (_) {
      // Camera/library permission denied or cancelled by the platform.
      return null;
    }
  }

  @override
  Future<PickedMedia?> pickDocument() async {
    try {
      final file = await FilePicker.pickFile();
      if (file == null) {
        return null;
      }
      final bytes = await file.readAsBytes();
      return PickedMedia(
        name: file.name,
        bytes: bytes,
        mimeType: _mimeTypeFor(file.extension),
        filePath: file.path,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void close() {}

  static String? _mimeTypeFor(String? extension) {
    switch (extension?.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      case 'pdf':
        return 'application/pdf';
      default:
        return null;
    }
  }
}
