import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../supabase/supabase_service.dart';
import '../storage/local_storage_service.dart';
import '../../data/models/user_profile_model.dart';

class AuthService {
  final SupabaseService _supabaseService;
  final LocalStorageService _storageService;

  AuthService(this._supabaseService, this._storageService);

  UserProfileModel? _currentUser;
  UserProfileModel? get currentUser => _currentUser;

  bool get isAuthenticated => _currentUser != null;

  Future<void> initSession() async {
    final cachedProfile = _storageService.getProfile();
    if (cachedProfile != null) {
      _currentUser = cachedProfile;
    }
  }

  Future<UserProfileModel> signUp({
    required String email,
    required String password,
    required String username,
    required String displayName,
  }) async {
    if (_supabaseService.isMockMode) {
      final newProfile = UserProfileModel(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        username: username.toLowerCase().trim(),
        displayName: displayName.trim(),
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
      );
      _currentUser = newProfile;
      await _storageService.saveProfile(newProfile);
      return newProfile;
    }

    final client = _supabaseService.client!;
    final response = await client.auth.signUp(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw Exception('Sign up failed: User is null');
    }

    final newProfile = UserProfileModel(
      id: user.id,
      username: username.toLowerCase().trim(),
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    );

    // Save profile to Supabase database
    await client.from('profiles').insert(newProfile.toJson());
    await _storageService.saveProfile(newProfile);
    _currentUser = newProfile;
    return newProfile;
  }

  Future<UserProfileModel> login({
    required String email,
    required String password,
  }) async {
    if (_supabaseService.isMockMode) {
      // Development fallback profile
      final devProfile = UserProfileModel(
        id: 'dev_user_alice',
        username: 'alice',
        displayName: 'Alice Cooper',
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
      );
      _currentUser = devProfile;
      await _storageService.saveProfile(devProfile);
      return devProfile;
    }

    final client = _supabaseService.client!;
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw Exception('Login failed');
    }

    final profileData = await client.from('profiles').select().eq('id', user.id).single();
    final profile = UserProfileModel.fromJson(profileData);

    _currentUser = profile;
    await _storageService.saveProfile(profile);
    return profile;
  }

  Future<void> logout() async {
    if (!_supabaseService.isMockMode && _supabaseService.client != null) {
      await _supabaseService.client!.auth.signOut();
    }
    _currentUser = null;
    await _storageService.saveProfile(UserProfileModel(
      id: '',
      username: '',
      displayName: '',
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    ));
  }

  Future<void> updateProfile(UserProfileModel updatedProfile) async {
    _currentUser = updatedProfile;
    await _storageService.saveProfile(updatedProfile);

    if (!_supabaseService.isMockMode && _supabaseService.client != null) {
      await _supabaseService.client!
          .from('profiles')
          .update(updatedProfile.toJson())
          .eq('id', updatedProfile.id);
    }
  }
}
