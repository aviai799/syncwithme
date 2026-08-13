import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/sync_badge.dart';
import '../../player/presentation/providers/player_provider.dart';

class TogetherHomeScreen extends StatefulWidget {
  const TogetherHomeScreen({Key? key}) : super(key: key);

  @override
  State<TogetherHomeScreen> createState() => _TogetherHomeScreenState();
}

class _TogetherHomeScreenState extends State<TogetherHomeScreen> {
  bool _isInSession = false;

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final currentSong = playerProvider.currentSong;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listen Together'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () {
              _showInviteSheet(context);
            },
          ),
        ],
      ),
      body: _isInSession
          ? _buildActiveSessionView(context, currentSong)
          : _buildLobbyView(context, currentSong),
    );
  }

  Widget _buildLobbyView(BuildContext context, dynamic currentSong) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                  child: const Icon(Icons.groups, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Listening Session',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Synchronize playback position & metadata with friends live.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isInSession = true;
              });
            },
            icon: const Icon(Icons.wifi_tethering),
            label: const Text('Create New Session'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 32),

          const Text(
            'ACTIVE FRIENDS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),

          GlassCard(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.surfaceLight,
                child: Text('B', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
              ),
              title: const Text('Bob Vance', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              subtitle: const Text('Listening to: Midnight Horizon', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              trailing: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isInSession = true;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Join'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSessionView(BuildContext context, dynamic currentSong) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LIVE SESSION',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: AppColors.textMuted),
              ),
              SyncBadge(isSynced: true),
            ],
          ),
          const Spacer(),

          // Participant Avatars
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary,
                child: Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
              ),
              SizedBox(width: 12),
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.secondary,
                child: Text('B', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Artwork & Song Info
          if (currentSong != null) ...[
            Text(
              currentSong.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              currentSong.artist,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
          ] else ...[
            const Text('No track playing', style: TextStyle(color: AppColors.textMuted)),
          ],

          const Spacer(),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showChatDrawer(context);
                  },
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('In-Session Chat'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isInSession = false;
                  });
                },
                icon: const Icon(Icons.call_end),
                label: const Text('Leave'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showInviteSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Invite Friends', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(child: Text('B')),
                title: const Text('Bob Vance', style: TextStyle(color: AppColors.textPrimary)),
                trailing: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invitation sent to Bob')));
                  },
                  child: const Text('Invite'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showChatDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Session Chat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Container(
                height: 200,
                color: AppColors.surfaceLight,
                padding: const EdgeInsets.all(12),
                child: const ListView(
                  children: [
                    Text('Alice: Loving this vibe! 🔥', style: TextStyle(color: AppColors.textPrimary)),
                    SizedBox(height: 6),
                    Text('Bob: Super crisp sync! 🎧', style: TextStyle(color: AppColors.secondary)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: TextField(
                      style: TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(hintText: 'Type a message...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: AppColors.secondary),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
