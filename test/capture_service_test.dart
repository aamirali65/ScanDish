import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:scandish/core/services/capture_service.dart';

void main() {
  group('FakeCaptureService', () {
    test('returns the configured result and records the source', () async {
      final service = FakeCaptureService();

      final result = await service.capture(CaptureSource.camera);
      await service.capture(CaptureSource.gallery);

      expect(result.status, CaptureStatus.success);
      expect(result.bytes, isNotEmpty);
      expect(result.label, 'fake-capture.jpg');
      expect(service.calls, [CaptureSource.camera, CaptureSource.gallery]);
    });

    test('can simulate a denied permission', () async {
      final service = FakeCaptureService(
        nextResult: const CaptureResult.permissionDenied(),
      );

      final result = await service.capture(CaptureSource.camera);

      expect(result.status, CaptureStatus.permissionDenied);
      expect(result.isSuccess, isFalse);
    });
  });

  group('platform error mapping', () {
    test('access denied and restricted codes become permissionDenied', () {
      for (final code in [
        'camera_access_denied',
        'photo_access_denied',
        'restricted',
      ]) {
        final result = ImagePickerCaptureService.mapPlatformError(
          PlatformException(code: code),
        );
        expect(result.status, CaptureStatus.permissionDenied, reason: code);
      }
    });

    test('missing camera becomes unavailable', () {
      final result = ImagePickerCaptureService.mapPlatformError(
        PlatformException(code: 'no_available_camera'),
      );
      expect(result.status, CaptureStatus.unavailable);
    });

    test('unknown errors become a retryable failure', () {
      final result = ImagePickerCaptureService.mapPlatformError(
        PlatformException(code: 'some_unknown_error'),
      );
      expect(result.status, CaptureStatus.failed);
    });
  });

  group('ImagePickerCaptureService with an injected picker', () {
    test('a null pick is a cancel, not an error', () async {
      final service = ImagePickerCaptureService(pickImage: (_) async => null);

      final result = await service.capture(CaptureSource.gallery);

      expect(result.status, CaptureStatus.cancelled);
    });

    test('a platform exception is mapped, not thrown', () async {
      final service = ImagePickerCaptureService(
        pickImage: (_) async =>
            throw PlatformException(code: 'camera_access_denied'),
      );

      final result = await service.capture(CaptureSource.camera);

      expect(result.status, CaptureStatus.permissionDenied);
    });

    test('a picked photo returns bytes and its name', () async {
      final file = XFile.fromData(
        Uint8List.fromList([1, 2, 3, 4]),
        name: 'fridge.jpg',
        mimeType: 'image/jpeg',
      );
      final service = ImagePickerCaptureService(pickImage: (_) async => file);

      final result = await service.capture(CaptureSource.camera);

      expect(result.status, CaptureStatus.success);
      expect(result.bytes, [1, 2, 3, 4]);
      expect(result.label, isNotEmpty);
    });
  });
}
