import 'package:flutter/foundation.dart';
import '../../../../services/music_library/music_scanner_service.dart';
import '../../../../services/storage/local_storage_service.dart';
import '../../../../data/models/song_model.dart';

class MusicProvider extends ChangeNotifier {
  final MusicScannerService _scannerService;
  final LocalStorageService _storageService;

  MusicProvider(this._scannerService, this._storageService) {
    init();
  }

  List<SongModel> _songs = [];
  List<SongModel> _recentlyPlayed = [];
  String _searchQuery = '';
  bool _isLoading = true;

  List<SongModel> get songs {
    if (_searchQuery.isEmpty) return _songs;
    final query = _searchQuery.toLowerCase();
    return _songs.where((s) {
      return s.title.toLowerCase().contains(query) ||
          s.artist.toLowerCase().contains(query) ||
          s.album.toLowerCase().contains(query);
    }).toList();
  }

  List<SongModel> get recentlyPlayed => _recentlyPlayed;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  List<String> get albums {
    final albumSet = _songs.map((s) => s.album).toSet();
    return albumSet.toList();
  }

  List<String> get artists {
    final artistSet = _songs.map((s) => s.artist).toSet();
    return artistSet.toList();
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _songs = await _scannerService.loadLibrary();
    _recentlyPlayed = _storageService.getRecentlyPlayed();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshLibrary() async {
    _isLoading = true;
    notifyListeners();

    _songs = await _scannerService.refreshLibrary();
    
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addRecentlyPlayed(SongModel song) async {
    await _storageService.addRecentlyPlayed(song);
    _recentlyPlayed = _storageService.getRecentlyPlayed();
    notifyListeners();
  }
}
