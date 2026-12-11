import 'package:flutter/material.dart';
import '../../data/models/sync_status.dart';

// Color-coded sync badge (green / amber / blue)
class CategorySyncBadge extends StatelessWidget {
  const CategorySyncBadge({
    super.key,
    required this.status,
    this.isSyncing = false,
  });

  final SyncStatus status;
  final bool isSyncing;

  @override
  Widget build(BuildContext context) {
    if (isSyncing || status == SyncStatus.pendingDelete) {
      return _buildChip(
        label: isSyncing ? 'Syncing' : 'Pending Delete',
        color: Colors.blue.shade700,
        icon: Icons.sync,
      );
    }

    if (status == SyncStatus.pendingCreate ||
        status == SyncStatus.pendingUpdate) {
      return _buildChip(
        label: status == SyncStatus.pendingCreate ? 'Pending Create' : 'Pending Update',
        color: Colors.amber.shade800,
        icon: Icons.schedule,
      );
    }

    return _buildChip(
      label: 'Synced',
      color: Colors.green.shade700,
      icon: Icons.check_circle,
    );
  }

  Widget _buildChip({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}