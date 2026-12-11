import 'package:flutter/material.dart';
import '../../domain/entities/category_entity.dart';

// Dual-option delete dialog: local-only removal vs permanent deletion
class DualDeleteDialog extends StatelessWidget {
  const DualDeleteDialog({
    super.key,
    required this.category,
    required this.onRemoveLocalOnly,
    required this.onDeletePermanently,
  });

  final CategoryEntity category;
  final VoidCallback onRemoveLocalOnly;
  final VoidCallback onDeletePermanently;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Category'),
      content: Text('Choose how to delete "${category.name}":'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            onRemoveLocalOnly();
          },
          icon: const Icon(Icons.phone_android),
          label: const Text('Device Only'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
            onDeletePermanently();
          },
          icon: const Icon(Icons.delete_forever),
          label: const Text('Delete Permanently'),
        ),
      ],
    );
  }
}