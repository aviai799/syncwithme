import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../screens/full_player_screen.dart';
import '../../../../core/constants/app_colors.dart';

class MiniPlayerWidget extends StatelessWidget {
  const MiniPlayerWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final currentSong = playerProvider.currentSong;

    if (currentSong == null) {
      return const SizedBox.shrink();
    }

    final progressRatio = playerProvider.duration.inMilliseconds > 0
        ? playerProvider.position.inMilliseconds / playerProvider.duration.inMilliseconds
        : 0.0;

    return Container(
      height: 64,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // Linear playback progress bar at the top of mini player
            LinearProgressIndicator(
              value: progressRatio.clamp(0.0, 1.0),
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              minHeight: 2.5,
            ),
            Expanded(
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FullPlayerScreen()),
                  );
                },
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: currentSong.artworkUrl != null && currentSong.artworkUrl!.isNotEmpty
                      ? Image.network(
                          currentSong.artworkUrl!,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildPlaceholder(),
                        )
                      : _buildPlaceholder(),
                ),
                title: Text(
                  currentSong.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  currentSong.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        playerProvider.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                        color: AppColors.secondary,
                        size: 36,
                      ),
                      onPressed: () {
                        playerProvider.togglePlayPause();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next, color: AppColors.textPrimary, size: 24),
                      onPressed: () {
                        playerProvider.skipNext();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 44,
      height: 44,
      color: AppColors.surfaceLight,
      child: const Icon(Icons.music_note, color: AppColors.primary, size: 22),
    );
  }
}
