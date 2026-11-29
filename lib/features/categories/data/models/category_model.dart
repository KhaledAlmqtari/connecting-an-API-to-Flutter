import '../../domain/entities/category_entity.dart';

class CategoryModel {
  final int id;
  final String name;
  final String? description;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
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

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      description: description,
    );
  }
}