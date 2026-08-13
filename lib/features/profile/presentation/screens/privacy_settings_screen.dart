import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({Key? key}) : super(key: key);

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  String _whoCanMessage = 'Everyone';
  String _whoCanInvite = 'Everyone';
  bool _showOnline = true;
  bool _showCurrentlyPlaying = true;
  bool _readReceipts = true;
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Who can message me
          ListTile(
            title: const Text('Who can message me?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text(_whoCanMessage, style: const TextStyle(color: AppColors.secondary)),
            trailing: DropdownButton<String>(
              value: _whoCanMessage,
              dropdownColor: AppColors.surface,
              style: const TextStyle(color: AppColors.textPrimary),
              underline: const SizedBox(),
              items: ['Everyone', 'Friends only', 'Nobody']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _whoCanMessage = val);
              },
            ),
          ),
          const Divider(color: AppColors.border),

          // Who can invite me
          ListTile(
            title: const Text('Who can invite me?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            subtitle: Text(_whoCanInvite, style: const TextStyle(color: AppColors.secondary)),
            trailing: DropdownButton<String>(
              value: _whoCanInvite,
              dropdownColor: AppColors.surface,
              style: const TextStyle(color: AppColors.textPrimary),
              underline: const SizedBox(),
              items: ['Everyone', 'Friends only', 'Nobody']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _whoCanInvite = val);
              },
            ),
          ),
          const Divider(color: AppColors.border),

          // Toggle Switches
          SwitchListTile(
            title: const Text('Show Online Status', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            activeColor: AppColors.secondary,
            value: _showOnline,
            onChanged: (val) => setState(() => _showOnline = val),
          ),
          SwitchListTile(
            title: const Text('Show Currently Playing', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            activeColor: AppColors.secondary,
            value: _showCurrentlyPlaying,
            onChanged: (val) => setState(() => _showCurrentlyPlaying = val),
          ),
          SwitchListTile(
            title: const Text('Read Receipts', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            activeColor: AppColors.secondary,
            value: _readReceipts,
            onChanged: (val) => setState(() => _readReceipts = val),
          ),
          SwitchListTile(
            title: const Text('Message Notifications', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            activeColor: AppColors.secondary,
            value: _notifications,
            onChanged: (val) => setState(() => _notifications = val),
          ),
        ],
      ),
    );
  }
}
