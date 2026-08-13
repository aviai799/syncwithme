import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class SyncBadge extends StatelessWidget {
  final bool isSynced;
  final String? label;

  const SyncBadge({
    Key? key,
    required this.isSynced,
    this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final statusColor = isSynced ? AppColors.synced : AppColors.reconnecting;
    final textLabel = label ?? (isSynced ? '● Synced' : '○ Reconnecting');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            textLabel,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
