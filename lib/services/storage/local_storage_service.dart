import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/song_model.dart';
import '../../data/models/playlist_model.dart';
import '../../data/models/user_profile_model.dart';
import '../../core/constants/app_constants.dart';

class LocalStorageService {
  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Profile Persistence
  Future<void> saveProfile(UserProfileModel profile) async {
    await _prefs.setString(AppConstants.keyUserProfile, jsonEncode(profile.toJson()));
  }

  UserProfileModel? getProfile() {
    final str = _prefs.getString(AppConstants.keyUserProfile);
    if (str == null) return null;
    try {
      return UserProfileModel.fromJson(jsonDecode(str));
    } catch (_) {
      return null;
    }
  }

  // Cached Music Library Index
  Future<void> saveCachedSongs(List<SongModel> songs) async {
    final listJson = songs.map((s) => s.toJson()).toList();
    await _prefs.setString(AppConstants.keyCachedSongs, jsonEncode(listJson));
  }

  List<SongModel> getCachedSongs() {
    final str = _prefs.getString(AppConstants.keyCachedSongs);
    if (str == null) return [];
    try {
      final List<dynamic> rawList = jsonDecode(str);
      return rawList.map((e) => SongModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  // Recently Played Songs
  Future<void> addRecentlyPlayed(SongModel song) async {
    final recent = getRecentlyPlayed();
    recent.removeWhere((s) => s.id == song.id);
    recent.insert(0, song);
    if (recent.length > 30) {
      recent.removeLast();
    }
    final listJson = recent.map((s) => s.toJson()).toList();
    await _prefs.setString(AppConstants.keyRecentlyPlayed, jsonEncode(listJson));
  }

  List<SongModel> getRecentlyPlayed() {
    final str = _prefs.getString(AppConstants.keyRecentlyPlayed);
    if (str == null) return [];
    try {
      final List<dynamic> rawList = jsonDecode(str);
      return rawList.map((e) => SongModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  // Playlists Storage
  Future<void> savePlaylists(List<PlaylistModel> playlists) async {
    final listJson = playlists.map((p) => p.toJson()).toList();
    await _prefs.setString(AppConstants.keyPlaylists, jsonEncode(listJson));
  }

  List<PlaylistModel> getPlaylists() {
    final str = _prefs.getString(AppConstants.keyPlaylists);
    if (str == null) return [];
    try {
      final List<dynamic> rawList = jsonDecode(str);
      return rawList.map((e) => PlaylistModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }
}
