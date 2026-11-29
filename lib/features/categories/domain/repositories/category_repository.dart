import '../../../../core/errors/failure.dart';
import '../entities/category_entity.dart';

abstract class CategoryRepository {
  Future<({List<CategoryEntity>? categories, Failure? failure})> getCategories();

  Future<({CategoryEntity? category, Failure? failure})> createCategory({
    required String name,
    String? description,
  });

  Future<({bool success, Failure? failure})> updateCategory({
    required int id,
    required String name,
    String? description,
  });

  Future<({bool success, Failure? failure})> deleteCategory(int id);
}