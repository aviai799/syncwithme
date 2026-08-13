import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../../data/models/song_model.dart';
import '../../core/utils/hash_util.dart';
import '../storage/local_storage_service.dart';

class MusicScannerService {
  final LocalStorageService _storageService;

  MusicScannerService(this._storageService);

  List<SongModel> _indexedSongs = [];
  List<SongModel> get indexedSongs => List.unmodifiable(_indexedSongs);

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  /// Loads cached songs first, or runs initial scan if empty.
  Future<List<SongModel>> loadLibrary() async {
    final cached = _storageService.getCachedSongs();
    if (cached.isNotEmpty) {
      _indexedSongs = cached;
      return _indexedSongs;
    }
    return refreshLibrary();
  }

  /// Checks and requests local storage/audio permissions.
  Future<bool> checkAndRequestPermission() async {
    if (Platform.isAndroid) {
      final audioStatus = await Permission.audio.status;
      if (audioStatus.isGranted) return true;

      final audioReq = await Permission.audio.request();
      if (audioReq.isGranted) return true;

      final storageStatus = await Permission.storage.status;
      if (storageStatus.isGranted) return true;

      final storageReq = await Permission.storage.request();
      return storageReq.isGranted;
    }
    return true;
  }

  /// Scans device storage for audio files or loads sample royalty-free demo tracks if empty.
  Future<List<SongModel>> refreshLibrary() async {
    _isScanning = true;

    final hasPermission = await checkAndRequestPermission();
    List<SongModel> discoveredSongs = [];

    if (hasPermission) {
      // Perform local device scan logic
      discoveredSongs = await _scanDeviceStorage();
    }

    // If no local songs found or on emulator/demo environment, supply clean sample tracks
    if (discoveredSongs.isEmpty) {
      discoveredSongs = _getSampleDemoTracks();
    }

    _indexedSongs = discoveredSongs;
    await _storageService.saveCachedSongs(_indexedSongs);
    _isScanning = false;
    return _indexedSongs;
  }

  Future<List<SongModel>> _scanDeviceStorage() async {
    List<SongModel> songs = [];
    try {
      final List<String> searchDirectories = [
        '/storage/emulated/0/Music',
        '/storage/emulated/0/Download',
      ];

      final supportedExtensions = ['.mp3', '.m4a', '.wav', '.flac', '.ogg'];

      for (var dirPath in searchDirectories) {
        final dir = Directory(dirPath);
        if (await dir.exists()) {
          final files = dir.listSync(recursive: true, followLinks: false);
          for (var entity in files) {
            if (entity is File) {
              final path = entity.path;
              final ext = path.toLowerCase();
              if (supportedExtensions.any((e) => ext.endsWith(e))) {
                final filename = path.split('/').last.replaceAll(RegExp(r'\.[^.]+$'), '');
                final parts = filename.split('-');
                
                final title = parts.length > 1 ? parts[1].trim() : filename;
                final artist = parts.length > 1 ? parts[0].trim() : 'Local Artist';
                final album = 'Local Library';
                const durationMs = 215000; // Default estimate if tags unparsed

                final song = SongModel.create(
                  title: title,
                  artist: artist,
                  album: album,
                  durationMs: durationMs,
                  localFilePath: path,
                  isAvailableLocally: true,
                );
                songs.add(song);
              }
            }
          }
        }
      }
    } catch (_) {
      // Fallback on error
    }
    return songs;
  }

  List<SongModel> _getSampleDemoTracks() {
    return [
      SongModel.create(
        title: 'Midnight Horizon',
        artist: 'Aetheria',
        album: 'Cybernetic Dreams',
        durationMs: 228000,
        genre: 'Synthwave',
        artworkUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=500',
        isAvailableLocally: true,
      ),
      SongModel.create(
        title: 'Neon Pulse',
        artist: 'RetroVibe',
        album: 'Future Nostalgia',
        durationMs: 194000,
        genre: 'Electronic',
        artworkUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=500',
        isAvailableLocally: true,
      ),
      SongModel.create(
        title: 'Starlight Echoes',
        artist: 'Lumina',
        album: 'Cosmic Journey',
        durationMs: 255000,
        genre: 'Ambient',
        artworkUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=500',
        isAvailableLocally: true,
      ),
      SongModel.create(
        title: 'Velvet Groove',
        artist: 'Soulwave',
        album: 'Urban Nights',
        durationMs: 210000,
        genre: 'Lo-Fi Jazz',
        artworkUrl: 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=500',
        isAvailableLocally: true,
      ),
    ];
  }
}
