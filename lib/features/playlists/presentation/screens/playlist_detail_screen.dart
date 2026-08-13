import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/playlist_model.dart';
import '../providers/playlist_provider.dart';
import '../../../music/presentation/providers/music_provider.dart';
import '../../../player/presentation/providers/player_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/song_tile.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final PlaylistModel playlist;

  const PlaylistDetailScreen({Key? key, required this.playlist}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final playlistProvider = context.watch<PlaylistProvider>();
    final musicProvider = context.watch<MusicProvider>();
    final playerProvider = context.watch<PlayerProvider>();

    final matchedSongs = playlistProvider.getSongsForPlaylist(playlist, musicProvider.songs);

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              playlistProvider.deletePlaylist(playlist.id);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Playlist Header Card
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: AppColors.surface,
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.playlist_play, color: AppColors.secondary, size: 48),
                ),
                const SizedBox(height: 12),
                Text(
                  playlist.name,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                if (playlist.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(playlist.description, style: const TextStyle(color: AppColors.textSecondary)),
                ],
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: matchedSongs.where((s) => s.isAvailableLocally).isNotEmpty
                      ? () {
                          final available = matchedSongs.where((s) => s.isAvailableLocally).toList();
                          if (available.isNotEmpty) {
                            playerProvider.playSong(available.first, queue: available);
                          }
                        }
                      : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play All'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),

          // Songs List / Reorderable
          Expanded(
            child: matchedSongs.isEmpty
                ? const Center(
                    child: Text('No songs in playlist', style: TextStyle(color: AppColors.textMuted)),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: matchedSongs.length,
                    onReorder: (oldIdx, newIdx) {
                      playlistProvider.reorderSongsInPlaylist(playlist.id, oldIdx, newIdx);
                    },
                    itemBuilder: (context, index) {
                      final song = matchedSongs[index];
                      return KeyedSubtree(
                        key: ValueKey(song.id + index.toString()),
                        child: SongTile(
                          song: song,
                          isPlaying: playerProvider.currentSong?.id == song.id,
                          onTap: () {
                            if (song.isAvailableLocally) {
                              playerProvider.playSong(song, queue: matchedSongs);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Song unavailable on this device'),
                                  backgroundColor: Colors.orangeAccent,
                                ),
                              );
                            }
                          },
                          onMoreTap: () {
                            playlistProvider.removeSongFromPlaylist(playlist.id, song.id);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
