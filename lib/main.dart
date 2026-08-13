import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'services/storage/local_storage_service.dart';
import 'services/supabase/supabase_service.dart';
import 'services/auth/auth_service.dart';
import 'services/music_library/music_scanner_service.dart';
import 'services/audio/audio_player_service.dart';

import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/music/presentation/providers/music_provider.dart';
import 'features/player/presentation/providers/player_provider.dart';
import 'features/playlists/presentation/providers/playlist_provider.dart';

import 'features/auth/presentation/screens/login_screen.dart';
import 'features/home/presentation/screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Storage Service
  final localStorageService = LocalStorageService();
  await localStorageService.init();

  // Initialize Supabase Service (with dev fallback mode)
  final supabaseService = SupabaseService();
  await supabaseService.initialize();

  // Initialize Core Services
  final authService = AuthService(supabaseService, localStorageService);
  final scannerService = MusicScannerService(localStorageService);
  final audioService = AudioPlayerService();

  runApp(
    SyncWithMeApp(
      localStorageService: localStorageService,
      authService: authService,
      scannerService: scannerService,
      audioService: audioService,
    ),
  );
}

class SyncWithMeApp extends StatelessWidget {
  final LocalStorageService localStorageService;
  final AuthService authService;
  final MusicScannerService scannerService;
  final AudioPlayerService audioService;

  const SyncWithMeApp({
    Key? key,
    required this.localStorageService,
    required this.authService,
    required this.scannerService,
    required this.audioService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => MusicProvider(scannerService, localStorageService)),
        ChangeNotifierProxyProvider<MusicProvider, PlayerProvider>(
          create: (ctx) => PlayerProvider(audioService, ctx.read<MusicProvider>()),
          update: (ctx, musicProv, playerProv) => playerProv ?? PlayerProvider(audioService, musicProv),
        ),
        ChangeNotifierProvider(create: (_) => PlaylistProvider(localStorageService)),
      ],
      child: MaterialApp(
        title: 'SyncWithMe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.status == AuthStatus.initial) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.purpleAccent),
        ),
      );
    }

    if (authProvider.isAuthenticated) {
      return const MainNavigationScreen();
    }

    return const LoginScreen();
  }
}
