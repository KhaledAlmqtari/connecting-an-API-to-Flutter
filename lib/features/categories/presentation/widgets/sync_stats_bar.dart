import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/category_controller.dart';

// Sync statistics summary bar with manual sync action
class SyncStatsBar extends StatelessWidget {
  const SyncStatsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CategoryController>();

    return Obx(() {
      return Card(
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatItem(
                label: 'Synced',
                count: controller.syncedCount,
                color: Colors.green.shade700,
              ),
              _StatItem(
                label: 'Pending',
                count: controller.pendingCount,
                color: Colors.amber.shade800,
              ),
              _StatItem(
                label: 'Total',
                count: controller.categories.length,
                color: Colors.blue.shade700,
              ),
              IconButton(
                onPressed: controller.isSyncing.value
                    ? null
                    : () => controller.syncCategories(showFeedback: true),
                icon: controller.isSyncing.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                tooltip: 'Sync now',
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}