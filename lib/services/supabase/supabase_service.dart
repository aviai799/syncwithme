import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool _isInitialized = false;
  bool _isMockMode = false;

  bool get isInitialized => _isInitialized;
  bool get isMockMode => _isMockMode;

  SupabaseClient? get client {
    if (_isInitialized && !_isMockMode) {
      return Supabase.instance.client;
    }
    return null;
  }

  Future<void> initialize({String? supabaseUrl, String? supabaseAnonKey}) async {
    final url = supabaseUrl ?? AppConstants.defaultSupabaseUrl;
    final key = supabaseAnonKey ?? AppConstants.defaultSupabaseAnonKey;

    if (url.contains('demo.supabase.co') || key.contains('demo-anon-key')) {
      _isMockMode = true;
      _isInitialized = true;
      return;
    }

    try {
      await Supabase.initialize(
        url: url,
        anonKey: key,
      );
      _isInitialized = true;
      _isMockMode = false;
    } catch (e) {
      // Fallback to development mock mode if network/credentials fail
      _isMockMode = true;
      _isInitialized = true;
    }
  }
}
