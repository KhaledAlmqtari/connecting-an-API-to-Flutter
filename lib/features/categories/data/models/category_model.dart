import '../../domain/entities/category_entity.dart';
import 'sync_status.dart';

class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final SyncStatus syncStatus;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.syncStatus = SyncStatus.synced,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      syncStatus: SyncStatus.fromValue(json['syncStatus']?.toString()),
    );
  }

  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      syncStatus: entity.syncStatus,
    );
  }

  Map<String, dynamic> toCreateJson() => {
        'name': name.trim(),
        'description': description?.trim(),
      };

  Map<String, dynamic> toUpdateJson() => {
        'id': id,
        'name': name.trim(),
        'description': description?.trim(),
      };

  Map<String, dynamic> toLocalMap() => {
        'id': id,
        'name': name,
        'description': description,
        'syncStatus': syncStatus.toValue(),
      };

  factory CategoryModel.fromLocalMap(Map<dynamic, dynamic> map) {
    return CategoryModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] ?? '').toString(),
      description: map['description']?.toString(),
      syncStatus: SyncStatus.fromValue(map['syncStatus']?.toString()),
    );
  }

  CategoryModel copyWith({
    int? id,
    String? name,
    String? description,
    SyncStatus? syncStatus,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      description: description,
      syncStatus: syncStatus,
    );
  }
}