import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';

enum CaptureSource { camera, gallery }

enum CaptureStatus { success, cancelled, permissionDenied, unavailable, failed }

/// Result of a capture attempt. [bytes] is used for an in-app preview so the
/// same code path works on Android, iOS and web (no `dart:io` file reads).
class CaptureResult {
  final CaptureStatus status;
  final Uint8List? bytes;
  final String? label;
  final String? message;

  const CaptureResult._(this.status, {this.bytes, this.label, this.message});

  const CaptureResult.success({required Uint8List bytes, required String label})
    : this._(CaptureStatus.success, bytes: bytes, label: label);

  const CaptureResult.cancelled() : this._(CaptureStatus.cancelled);

  const CaptureResult.permissionDenied([String? message])
    : this._(CaptureStatus.permissionDenied, message: message);

  const CaptureResult.unavailable([String? message])
    : this._(CaptureStatus.unavailable, message: message);

  const CaptureResult.failed([String? message])
    : this._(CaptureStatus.failed, message: message);

  bool get isSuccess => status == CaptureStatus.success;
}

/// Boundary for camera and gallery capture. Tests and platforms without a
/// picker use [FakeCaptureService]; the real implementation wraps image_picker.
abstract class CaptureService {
  Future<CaptureResult> capture(CaptureSource source);
}

/// A photo the user captured and that is waiting to be analysed.
class CapturedScan {
  final Uint8List bytes;
  final String label;
  final CaptureSource source;

  const CapturedScan({
    required this.bytes,
    required this.label,
    required this.source,
  });
}

/// Signature of the picker call, so tests can simulate errors without a device.
typedef PickImage = Future<XFile?> Function(ImageSource source);

class ImagePickerCaptureService implements CaptureService {
  ImagePickerCaptureService({PickImage? pickImage, this.maxWidth = 1600})
    : _pickImage = pickImage ?? _defaultPickImage;

  final PickImage _pickImage;
  final double maxWidth;

  static Future<XFile?> _defaultPickImage(ImageSource source) {
    return ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
  }

  @override
  Future<CaptureResult> capture(CaptureSource source) async {
    try {
      final file = await _pickImage(
        source == CaptureSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
      );
      if (file == null) return const CaptureResult.cancelled();
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return const CaptureResult.failed(
          'The photo is empty. Please take another one.',
        );
      }
      final label = file.name.isEmpty ? 'photo.jpg' : file.name;
      return CaptureResult.success(bytes: bytes, label: label);
    } on PlatformException catch (error) {
      return ImagePickerCaptureService.mapPlatformError(error);
    } on UnimplementedError {
      return const CaptureResult.unavailable(
        'This device cannot open the camera.',
      );
    } catch (_) {
      return const CaptureResult.failed(
        'The photo could not be read. Please try again.',
      );
    }
  }

  /// Maps platform error codes to user-facing states. Exposed for tests.
  static CaptureResult mapPlatformError(PlatformException error) {
    final code = error.code.toLowerCase();
    if (code.contains('access_denied') ||
        code.contains('permission') ||
        code.contains('restricted')) {
      return const CaptureResult.permissionDenied();
    }
    if (code.contains('no_available_camera') || code.contains('camera')) {
      return const CaptureResult.unavailable(
        'This device has no usable camera.',
      );
    }
    if (code.contains('photo_access_denied')) {
      return const CaptureResult.permissionDenied();
    }
    return const CaptureResult.failed(
      'The camera or gallery could not open. Please try again.',
    );
  }
}

/// Deterministic implementation used by tests and by platforms where capture is
/// not configured yet. Set [nextResult] to choose the outcome.
class FakeCaptureService implements CaptureService {
  FakeCaptureService({CaptureResult? nextResult})
    : nextResult = nextResult ?? _defaultSuccess;

  CaptureResult nextResult;
  final List<CaptureSource> calls = [];

  static Uint8List get _defaultBytes =>
      Uint8List.fromList(List<int>.filled(64, 7));

  static final CaptureResult _defaultSuccess = CaptureResult.success(
    bytes: _defaultBytes,
    label: 'fake-capture.jpg',
  );

  @override
  Future<CaptureResult> capture(CaptureSource source) async {
    calls.add(source);
    return nextResult;
  }
}
