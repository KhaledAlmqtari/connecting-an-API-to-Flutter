import '../../data/models/sync_status.dart';

class CategoryEntity {
  final int id;
  final String name;
  final String? description;
  final SyncStatus syncStatus;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.description,
    this.syncStatus = SyncStatus.synced,
  });

  CategoryEntity copyWith({
    int? id,
    String? name,
    String? description,
    SyncStatus? syncStatus,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}