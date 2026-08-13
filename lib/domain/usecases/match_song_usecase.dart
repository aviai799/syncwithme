import '../../data/models/song_model.dart';
import '../../core/utils/hash_util.dart';

enum MatchConfidence { exactHash, titleArtistDuration, normalizedTitleArtist, none }

class SongMatchResult {
  final SongModel? matchedSong;
  final MatchConfidence confidence;
  final String message;

  SongMatchResult({
    this.matchedSong,
    required this.confidence,
    required this.message,
  });
}

class MatchSongUseCase {
  /// Matches a host's track metadata against the guest's local music index.
  SongMatchResult match({
    required String targetHashId,
    required String title,
    required String artist,
    required String album,
    required int durationMs,
    required List<SongModel> localSongs,
  }) {
    if (localSongs.isEmpty) {
      return SongMatchResult(
        confidence: MatchConfidence.none,
        message: "We couldn't find this song on your device.",
      );
    }

    // Priority 1: Exact deterministic song_id hash match
    for (var song in localSongs) {
      if (song.id == targetHashId) {
        return SongMatchResult(
          matchedSong: song,
          confidence: MatchConfidence.exactHash,
          message: 'Exact match found by song hash.',
        );
      }
    }

    final targetNormTitle = HashUtil.normalize(title);
    final targetNormArtist = HashUtil.normalize(artist);
    final targetSec = (durationMs / 1000).round();

    // Priority 2: Title + Artist + Duration match (within 3s tolerance)
    for (var song in localSongs) {
      final songNormTitle = HashUtil.normalize(song.title);
      final songNormArtist = HashUtil.normalize(song.artist);
      final songSec = (song.durationMs / 1000).round();

      if (songNormTitle == targetNormTitle &&
          songNormArtist == targetNormArtist &&
          (songSec - targetSec).abs() <= 3) {
        return SongMatchResult(
          matchedSong: song,
          confidence: MatchConfidence.titleArtistDuration,
          message: 'Match found by Title, Artist, and Duration.',
        );
      }
    }

    // Priority 3: Normalized Title + Artist match
    for (var song in localSongs) {
      final songNormTitle = HashUtil.normalize(song.title);
      final songNormArtist = HashUtil.normalize(song.artist);

      if (songNormTitle == targetNormTitle && songNormArtist == targetNormArtist) {
        return SongMatchResult(
          matchedSong: song,
          confidence: MatchConfidence.normalizedTitleArtist,
          message: 'Match found by Title and Artist.',
        );
      }
    }

    // Priority 4: No match found automatically
    return SongMatchResult(
      confidence: MatchConfidence.none,
      message: "We couldn't find this song on your device.",
    );
  }
}
