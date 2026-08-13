import 'package:flutter_test/flutter_test.dart';
import '../../lib/domain/usecases/match_song_usecase.dart';
import '../../lib/data/models/song_model.dart';
import '../../lib/core/utils/hash_util.dart';

void main() {
  group('MatchSongUseCase 4-Tier Matching Tests', () {
    late MatchSongUseCase matcher;
    late SongModel localSong1;
    late SongModel localSong2;

    setUp(() {
      matcher = MatchSongUseCase();
      localSong1 = SongModel.create(
        title: 'Midnight Horizon',
        artist: 'Aetheria',
        album: 'Cybernetic Dreams',
        durationMs: 228000,
      );

      localSong2 = SongModel.create(
        title: 'Neon Pulse',
        artist: 'RetroVibe',
        album: 'Future Nostalgia',
        durationMs: 194000,
      );
    });

    test('Priority 1: Matches exact deterministic song_id', () {
      final result = matcher.match(
        targetHashId: localSong1.id,
        title: 'Different Title',
        artist: 'Different Artist',
        album: 'Different Album',
        durationMs: 100000,
        localSongs: [localSong1, localSong2],
      );

      expect(result.confidence, equals(MatchConfidence.exactHash));
      expect(result.matchedSong?.id, equals(localSong1.id));
    });

    test('Priority 2: Matches by Title, Artist, and Duration when hash differs', () {
      final result = matcher.match(
        targetHashId: 'non_existent_hash',
        title: 'Midnight Horizon',
        artist: 'Aetheria',
        album: 'Unknown Album Tag',
        durationMs: 228200, // within 3 seconds
        localSongs: [localSong1, localSong2],
      );

      expect(result.confidence, equals(MatchConfidence.titleArtistDuration));
      expect(result.matchedSong?.id, equals(localSong1.id));
    });

    test('Priority 3: Matches by Normalized Title and Artist', () {
      final result = matcher.match(
        targetHashId: 'non_existent_hash',
        title: 'midnight horizon!',
        artist: 'aetheria',
        album: 'Cybernetic Dreams',
        durationMs: 150000, // duration differs significantly
        localSongs: [localSong1, localSong2],
      );

      expect(result.confidence, equals(MatchConfidence.normalizedTitleArtist));
      expect(result.matchedSong?.id, equals(localSong1.id));
    });

    test('Priority 4: Returns none when song is unavailable on device', () {
      final result = matcher.match(
        targetHashId: 'non_existent_hash',
        title: 'Unheard Song',
        artist: 'Unknown Artist',
        album: 'No Album',
        durationMs: 300000,
        localSongs: [localSong1, localSong2],
      );

      expect(result.confidence, equals(MatchConfidence.none));
      expect(result.matchedSong, isNull);
      expect(result.message, equals("We couldn't find this song on your device."));
    });
  });
}
