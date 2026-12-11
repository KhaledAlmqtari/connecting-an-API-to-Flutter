import '../../domain/entities/category_entity.dart';

// Unified local storage contract implemented by both Drift and Hive
abstract class CategoryLocalSource {
  Future<List<CategoryEntity>> getAllCategories();
  Future<List<CategoryEntity>> getPendingCategories();
  Future<CategoryEntity?> getById(int id);
  Future<void> upsertCategory(CategoryEntity category);
  Future<void> markAsSynced({
    required int oldId,
    required CategoryEntity syncedCategory,
  });
  Future<void> removeLocalOnly(int id);
  Future<void> deletePermanently(int id);
  Future<void> mergeRemoteCategories(List<CategoryEntity> remoteCategories);
}