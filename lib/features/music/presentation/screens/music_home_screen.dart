import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../../player/presentation/providers/player_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/song_tile.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../playlists/presentation/screens/playlists_screen.dart';

class MusicHomeScreen extends StatefulWidget {
  const MusicHomeScreen({Key? key}) : super(key: key);

  @override
  State<MusicHomeScreen> createState() => _MusicHomeScreenState();
}

class _MusicHomeScreenState extends State<MusicHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MusicProvider>();
    final playerProvider = context.watch<PlayerProvider>();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Row(
          children: [
            Icon(Icons.library_music, color: AppColors.secondary),
            SizedBox(width: 8),
            Text(
              'Music Library',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: musicProvider.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary),
                  )
                : const Icon(Icons.refresh, color: AppColors.textPrimary),
            tooltip: 'Refresh Library',
            onPressed: () {
              musicProvider.refreshLibrary();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.secondary,
          labelColor: AppColors.secondary,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Songs'),
            Tab(text: 'Recently Played'),
            Tab(text: 'Playlists'),
            Tab(text: 'Albums'),
            Tab(text: 'Artists'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => musicProvider.setSearchQuery(val),
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search songs, artists, albums...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. Songs List Tab
                _buildSongsTab(musicProvider, playerProvider),

                // 2. Recently Played Tab
                _buildRecentlyPlayedTab(musicProvider, playerProvider),

                // 3. Playlists Tab
                const PlaylistsScreen(),

                // 4. Albums Tab
                _buildAlbumsTab(musicProvider),

                // 5. Artists Tab
                _buildArtistsTab(musicProvider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongsTab(MusicProvider musicProvider, PlayerProvider playerProvider) {
    if (musicProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final songs = musicProvider.songs;

    if (songs.isEmpty) {
      return const Center(
        child: Text(
          'No songs found on device.\nTap refresh to scan.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        final isPlaying = playerProvider.currentSong?.id == song.id;

        return SongTile(
          song: song,
          isPlaying: isPlaying,
          onTap: () {
            playerProvider.playSong(song, queue: songs);
          },
        );
      },
    );
  }

  Widget _buildRecentlyPlayedTab(MusicProvider musicProvider, PlayerProvider playerProvider) {
    final recent = musicProvider.recentlyPlayed;

    if (recent.isEmpty) {
      return const Center(
        child: Text(
          'No recently played tracks yet.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: recent.length,
      itemBuilder: (context, index) {
        final song = recent[index];
        final isPlaying = playerProvider.currentSong?.id == song.id;

        return SongTile(
          song: song,
          isPlaying: isPlaying,
          onTap: () {
            playerProvider.playSong(song, queue: recent);
          },
        );
      },
    );
  }

  Widget _buildAlbumsTab(MusicProvider musicProvider) {
    final albums = musicProvider.albums;

    if (albums.isEmpty) {
      return const Center(child: Text('No albums found', style: TextStyle(color: AppColors.textMuted)));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final albumName = albums[index];
        return GlassCard(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.album, size: 48, color: AppColors.primaryLight),
              const SizedBox(height: 8),
              Text(
                albumName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildArtistsTab(MusicProvider musicProvider) {
    final artists = musicProvider.artists;

    if (artists.isEmpty) {
      return const Center(child: Text('No artists found', style: TextStyle(color: AppColors.textMuted)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artistName = artists[index];
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.surfaceLight,
                child: Icon(Icons.person, color: AppColors.secondary),
              ),
              const SizedBox(width: 16),
              Text(
                artistName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
            ],
          ),
        );
      },
    );
  }
}
