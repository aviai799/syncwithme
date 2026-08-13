class AppConstants {
  AppConstants._();

  static const String appName = 'SyncWithMe';
  static const String appTagline = 'Your music. Your friends. Together.';

  // Storage Keys
  static const String keyAuthToken = 'syncwithme_auth_token';
  static const String keyUserProfile = 'syncwithme_user_profile';
  static const String keyDeviceId = 'syncwithme_device_id';
  static const String keyCachedSongs = 'syncwithme_cached_songs';
  static const String keyPlaylists = 'syncwithme_playlists';
  static const String keyRecentlyPlayed = 'syncwithme_recently_played';

  // Synchronization Constants
  static const int syncTargetDriftMs = 250;
  static const int maxVoiceMessageDurationSeconds = 300; // 5 minutes

  // Default Supabase Config Placeholders
  static const String defaultSupabaseUrl = 'https://demo.supabase.co';
  static const String defaultSupabaseAnonKey = 'demo-anon-key';
}
