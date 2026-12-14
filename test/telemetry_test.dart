import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/logging/app_logger.dart';
import 'package:scandish/core/telemetry/telemetry.dart';

class _RecordingSink implements LogSink {
  final List<String> lines = [];

  @override
  void write(
    LogLevel level,
    String tag,
    String message, [
    Object? error,
    StackTrace? stack,
  ]) {
    lines.add('${level.name}|$tag|$message');
  }
}

void main() {
  group('LoggingTelemetry', () {
    late LogSink original;
    late _RecordingSink sink;

    setUp(() {
      original = AppLogger.sink;
      sink = _RecordingSink();
      AppLogger.sink = sink;
    });

    tearDown(() => AppLogger.sink = original);

    test('writes the event name and coarse properties', () {
      const LoggingTelemetry().track(
        TelemetryEvent.purchaseCompleted,
        properties: {'plan': 'annual'},
      );

      expect(sink.lines, hasLength(1));
      expect(sink.lines.single, contains('purchase_completed'));
      expect(sink.lines.single, contains('plan=annual'));
      expect(sink.lines.single, startsWith('info|telemetry|'));
    });

    test('writes an event without properties', () {
      const LoggingTelemetry().track(TelemetryEvent.scanStarted);

      expect(sink.lines.single, endsWith('scan_started'));
    });

    test('no-op telemetry writes nothing', () {
      const NoOpTelemetry().track(TelemetryEvent.scanFailed);

      expect(sink.lines, isEmpty);
    });
  });
}
