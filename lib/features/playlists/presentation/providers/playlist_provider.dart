import 'package:flutter/foundation.dart';
import '../../../../data/models/playlist_model.dart';
import '../../../../data/models/song_model.dart';
import '../../../../services/storage/local_storage_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final LocalStorageService _storageService;

  PlaylistProvider(this._storageService) {
    _init();
  }

  List<PlaylistModel> _playlists = [];
  List<PlaylistModel> get playlists => List.unmodifiable(_playlists);

  void _init() {
    _playlists = _storageService.getPlaylists();
    if (_playlists.isEmpty) {
      // Create sample default playlist
      final defaultPlaylist = PlaylistModel(
        id: 'pl_favorites',
        userId: 'local_user',
        name: 'My Favorites',
        description: 'Your top saved tracks',
        songIds: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      _playlists = [defaultPlaylist];
      _save();
    }
  }

  Future<void> _save() async {
    await _storageService.savePlaylists(_playlists);
    notifyListeners();
  }

  Future<PlaylistModel> createPlaylist(String name, {String description = ''}) async {
    final newPlaylist = PlaylistModel(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'local_user',
      name: name.trim(),
      description: description.trim(),
      songIds: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _playlists.add(newPlaylist);
    await _save();
    return newPlaylist;
  }

  Future<void> renamePlaylist(String playlistId, String newName) async {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      _playlists[index] = _playlists[index].copyWith(
        name: newName.trim(),
        updatedAt: DateTime.now(),
      );
      await _save();
    }
  }

  Future<void> deletePlaylist(String playlistId) async {
    _playlists.removeWhere((p) => p.id == playlistId);
    await _save();
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      final currentIds = List<String>.from(_playlists[index].songIds);
      if (!currentIds.contains(songId)) {
        currentIds.add(songId);
        _playlists[index] = _playlists[index].copyWith(
          songIds: currentIds,
          updatedAt: DateTime.now(),
        );
        await _save();
      }
    }
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      final currentIds = List<String>.from(_playlists[index].songIds);
      currentIds.remove(songId);
      _playlists[index] = _playlists[index].copyWith(
        songIds: currentIds,
        updatedAt: DateTime.now(),
      );
      await _save();
    }
  }

  Future<void> reorderSongsInPlaylist(String playlistId, int oldIndex, int newIndex) async {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      final songIds = List<String>.from(_playlists[index].songIds);
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = songIds.removeAt(oldIndex);
      songIds.insert(newIndex, item);
      _playlists[index] = _playlists[index].copyWith(
        songIds: songIds,
        updatedAt: DateTime.now(),
      );
      await _save();
    }
  }

  List<SongModel> getSongsForPlaylist(PlaylistModel playlist, List<SongModel> localSongs) {
    List<SongModel> result = [];
    for (var id in playlist.songIds) {
      final matched = localSongs.firstWhere(
        (s) => s.id == id,
        orElse: () => SongModel(
          id: id,
          title: 'Song unavailable on this device',
          artist: 'Unknown',
          album: 'Unknown',
          durationMs: 0,
          isAvailableLocally: false,
        ),
      );
      result.add(matched);
    }
    return result;
  }
}
