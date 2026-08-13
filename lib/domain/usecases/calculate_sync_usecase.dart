import '../../core/constants/app_constants.dart';

class SyncAdjustment {
  final bool shouldSeek;
  final int targetPositionMs;
  final int driftMs;
  final String statusMessage;

  SyncAdjustment({
    required this.shouldSeek,
    required this.targetPositionMs,
    required this.driftMs,
    required this.statusMessage,
  });
}

class CalculateSyncUseCase {
  /// Calculates the expected playback position using server timestamp offset
  /// and determines whether drift correction seek is necessary.
  SyncAdjustment calculateTargetPosition({
    required int eventPositionMs,
    required int eventServerTimestampMs,
    required int currentServerTimestampMs,
    required int currentLocalPositionMs,
    int driftThresholdMs = AppConstants.syncTargetDriftMs,
  }) {
    final elapsedServerTimeMs = (currentServerTimestampMs - eventServerTimestampMs);
    final validElapsedMs = elapsedServerTimeMs > 0 ? elapsedServerTimeMs : 0;
    
    final targetPositionMs = eventPositionMs + validElapsedMs;
    final driftMs = (currentLocalPositionMs - targetPositionMs).abs();

    if (driftMs > driftThresholdMs) {
      return SyncAdjustment(
        shouldSeek: true,
        targetPositionMs: targetPositionMs,
        driftMs: driftMs,
        statusMessage: 'Drift detected ($driftMs ms). Correcting position to $targetPositionMs ms.',
      );
    }

    return SyncAdjustment(
      shouldSeek: false,
      targetPositionMs: targetPositionMs,
      driftMs: driftMs,
      statusMessage: 'In sync (Drift: $driftMs ms).',
    );
  }
}
