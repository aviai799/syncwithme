import 'package:crypto/crypto.dart';
import 'dart:convert';

class HashUtil {
  HashUtil._();

  /// Normalizes a string by converting to lower case, trimming whitespace,
  /// and stripping non-alphanumeric characters.
  static String normalize(String text) {
    return text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  /// Generates a deterministic song ID string using normalized title, artist, album, and duration.
  static String generateSongId({
    required String title,
    required String artist,
    required String album,
    required int durationMs,
  }) {
    final normTitle = normalize(title);
    final normArtist = normalize(artist);
    final normAlbum = normalize(album);
    
    // Round duration to nearest second (1000ms) to allow minor tagging variations across devices
    final normalizedDuration = (durationMs / 1000).round();

    final rawString = '$normTitle|$normArtist|$normAlbum|$normalizedDuration';
    final bytes = utf8.encode(rawString);
    final digest = sha256.convert(bytes);
    
    return digest.toString().substring(0, 16);
  }
}
