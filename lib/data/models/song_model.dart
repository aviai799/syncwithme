import '../../core/utils/hash_util.dart';

class SongModel {
  final String id; // Deterministic hash
  final String title;
  final String artist;
  final String album;
  final String albumArtist;
  final int durationMs;
  final int trackNumber;
  final String genre;
  final String? localFilePath;
  final String? artworkUrl;
  final bool isAvailableLocally;

  SongModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.albumArtist = '',
    required this.durationMs,
    this.trackNumber = 0,
    this.genre = '',
    this.localFilePath,
    this.artworkUrl,
    this.isAvailableLocally = true,
  });

  factory SongModel.create({
    required String title,
    required String artist,
    required String album,
    String albumArtist = '',
    required int durationMs,
    int trackNumber = 0,
    String genre = '',
    String? localFilePath,
    String? artworkUrl,
    bool isAvailableLocally = true,
  }) {
    final songId = HashUtil.generateSongId(
      title: title,
      artist: artist,
      album: album,
      durationMs: durationMs,
    );

    return SongModel(
      id: songId,
      title: title,
      artist: artist,
      album: album,
      albumArtist: albumArtist,
      durationMs: durationMs,
      trackNumber: trackNumber,
      genre: genre,
      localFilePath: localFilePath,
      artworkUrl: artworkUrl,
      isAvailableLocally: isAvailableLocally,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'albumArtist': albumArtist,
      'durationMs': durationMs,
      'trackNumber': trackNumber,
      'genre': genre,
      'localFilePath': localFilePath,
      'artworkUrl': artworkUrl,
      'isAvailableLocally': isAvailableLocally,
    };
  }

  factory SongModel.fromJson(Map<String, dynamic> json) {
    return SongModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Unknown Title',
      artist: json['artist'] as String? ?? 'Unknown Artist',
      album: json['album'] as String? ?? 'Unknown Album',
      albumArtist: json['albumArtist'] as String? ?? '',
      durationMs: json['durationMs'] as int? ?? 0,
      trackNumber: json['trackNumber'] as int? ?? 0,
      genre: json['genre'] as String? ?? '',
      localFilePath: json['localFilePath'] as String?,
      artworkUrl: json['artworkUrl'] as String?,
      isAvailableLocally: json['isAvailableLocally'] as bool? ?? false,
    );
  }

  SongModel copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? albumArtist,
    int? durationMs,
    int? trackNumber,
    String? genre,
    String? localFilePath,
    String? artworkUrl,
    bool? isAvailableLocally,
  }) {
    return SongModel(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumArtist: albumArtist ?? this.albumArtist,
      durationMs: durationMs ?? this.durationMs,
      trackNumber: trackNumber ?? this.trackNumber,
      genre: genre ?? this.genre,
      localFilePath: localFilePath ?? this.localFilePath,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      isAvailableLocally: isAvailableLocally ?? this.isAvailableLocally,
    );
  }
}
