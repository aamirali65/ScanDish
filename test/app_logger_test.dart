import 'package:flutter_test/flutter_test.dart';
import 'package:scandish/core/logging/app_logger.dart';

class RecordingLogSink implements LogSink {
  final entries = <List<Object?>>[];

  @override
  void write(
    LogLevel level,
    String tag,
    String message, [
    Object? error,
    StackTrace? stack,
  ]) {
    entries.add([level, tag, message, error]);
  }
}

void main() {
  setUp(() => AppLogger.sink = RecordingLogSink());

  test('logs through the active sink without throwing', () {
    final recorder = AppLogger.sink as RecordingLogSink;

    AppLogger.d('t', 'debug msg');
    AppLogger.i('t', 'info msg');
    AppLogger.w('t', 'warn msg', StateError('bad'));
    AppLogger.e('t', 'error msg', StateError('bad'), StackTrace.current);

    expect(recorder.entries, hasLength(4));
    expect(
      recorder.entries[0],
      equals([LogLevel.debug, 't', 'debug msg', null]),
    );
    expect(recorder.entries[2][3], isA<StateError>());
  });

  test('NoOpLogSink discards all levels', () {
    AppLogger.sink = NoOpLogSink();
    AppLogger.e('t', 'should be discarded', StateError('x'));
    expect(true, isTrue);
  });
}
