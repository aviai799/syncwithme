import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/utils/hash_util.dart';

void main() {
  group('HashUtil Deterministic Hashing Tests', () {
    test('normalize removes special characters and whitespace', () {
      final input = '  Midnight--Horizon! (Remix) ';
      final normalized = HashUtil.normalize(input);
      expect(normalized, equals('midnighthorizonremix'));
    });

    test('generateSongId yields identical 16-char hash for same metadata', () {
      final id1 = HashUtil.generateSongId(
        title: 'Midnight Horizon',
        artist: 'Aetheria',
        album: 'Cybernetic Dreams',
        durationMs: 228000,
      );

      final id2 = HashUtil.generateSongId(
        title: 'midnight horizon',
        artist: 'AETHERIA',
        album: 'Cybernetic Dreams!',
        durationMs: 228400, // within rounded second (228s)
      );

      expect(id1, equals(id2));
      expect(id1.length, equals(16));
    });

    test('generateSongId yields different hash for different track titles', () {
      final id1 = HashUtil.generateSongId(
        title: 'Midnight Horizon',
        artist: 'Aetheria',
        album: 'Cybernetic Dreams',
        durationMs: 228000,
      );

      final id2 = HashUtil.generateSongId(
        title: 'Neon Pulse',
        artist: 'Aetheria',
        album: 'Cybernetic Dreams',
        durationMs: 228000,
      );

      expect(id1, isNot(equals(id2)));
    });
  });
}
