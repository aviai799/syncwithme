import 'package:flutter_test/flutter_test.dart';
import '../../lib/domain/usecases/calculate_sync_usecase.dart';

void main() {
  group('CalculateSyncUseCase Playback Synchronization Tests', () {
    late CalculateSyncUseCase syncUseCase;

    setUp(() {
      syncUseCase = CalculateSyncUseCase();
    });

    test('Calculates expected target position accurately with server elapsed time', () {
      final result = syncUseCase.calculateTargetPosition(
        eventPositionMs: 10000, // 10 seconds into track
        eventServerTimestampMs: 1000000,
        currentServerTimestampMs: 1002000, // 2 seconds elapsed
        currentLocalPositionMs: 12100, // 12.1s (drift: 100ms)
      );

      expect(result.targetPositionMs, equals(12000));
      expect(result.driftMs, equals(100));
      expect(result.shouldSeek, isFalse); // Below 250ms threshold
    });

    test('Triggers seek position adjustment when drift exceeds threshold', () {
      final result = syncUseCase.calculateTargetPosition(
        eventPositionMs: 10000,
        eventServerTimestampMs: 1000000,
        currentServerTimestampMs: 1002000, // target = 12000ms
        currentLocalPositionMs: 12600, // drift: 600ms
        driftThresholdMs: 250,
      );

      expect(result.targetPositionMs, equals(12000));
      expect(result.driftMs, equals(600));
      expect(result.shouldSeek, isTrue);
    });
  });
}
