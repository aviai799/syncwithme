import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/song_tile.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final queue = playerProvider.queue;
    final currentSong = playerProvider.currentSong;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Playing Queue'),
      ),
      body: queue.isEmpty
          ? const Center(
              child: Text(
                'Queue is empty',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: queue.length,
              onReorder: (oldIndex, newIndex) {
                playerProvider.reorderQueue(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final song = queue[index];
                final isPlaying = currentSong?.id == song.id;

                return KeyedSubtree(
                  key: ValueKey(song.id + index.toString()),
                  child: SongTile(
                    song: song,
                    isPlaying: isPlaying,
                    onTap: () {
                      playerProvider.playSong(song);
                    },
                    onMoreTap: () {},
                  ),
                );
              },
            ),
    );
  }
}
