import 'package:hive/hive.dart';
import '../../../domain/entities/category_entity.dart';
import '../../models/category_model.dart';
import '../../models/sync_status.dart';
import '../category_local_source.dart';

// Hive (NoSQL) implementation of CategoryLocalSource
class HiveCategoryLocalSource implements CategoryLocalSource {
  HiveCategoryLocalSource(this._box);

  final Box _box;

  String _key(int id) => id.toString();

  CategoryEntity? _readByKey(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    return CategoryModel.fromLocalMap(raw).toEntity();
  }

  @override
  Future<List<CategoryEntity>> getAllCategories() async {
    final items = <CategoryEntity>[];
    for (final raw in _box.values) {
      final entity = CategoryModel.fromLocalMap(raw).toEntity();
      if (entity.syncStatus != SyncStatus.pendingDelete) {
        items.add(entity);
      }
    }
    return items;
  }

  @override
  Future<List<CategoryEntity>> getPendingCategories() async {
    final pending = <CategoryEntity>[];
    for (final raw in _box.values) {
      final entity = CategoryModel.fromLocalMap(raw).toEntity();
      if (entity.syncStatus == SyncStatus.pendingCreate ||
          entity.syncStatus == SyncStatus.pendingUpdate ||
          entity.syncStatus == SyncStatus.pendingDelete) {
        pending.add(entity);
      }
    }
    return pending;
  }

  @override
  Future<CategoryEntity?> getById(int id) async {
    return _readByKey(_key(id));
  }

  @override
  Future<void> upsertCategory(CategoryEntity category) async {
    final map = CategoryModel.fromEntity(category).toLocalMap();
    await _box.put(_key(category.id), map);
  }

  @override
  Future<void> markAsSynced({
    required int oldId,
    required CategoryEntity syncedCategory,
  }) async {
    if (oldId != syncedCategory.id) {
      await _box.delete(_key(oldId));
    }
    final clean = syncedCategory.copyWith(syncStatus: SyncStatus.synced);
    await _box.put(_key(clean.id), CategoryModel.fromEntity(clean).toLocalMap());
  }

  @override
  Future<void> removeLocalOnly(int id) async {
    await _box.delete(_key(id));
  }

  @override
  Future<void> deletePermanently(int id) async {
    await _box.delete(_key(id));
  }

  @override
  Future<void> mergeRemoteCategories(List<CategoryEntity> remoteCategories) async {
    final pending = await getPendingCategories();
    final pendingKeys = pending.map((e) => _key(e.id)).toSet();

    final keysToDelete = _box.keys
        .map((k) => k.toString())
        .where((k) => !pendingKeys.contains(k))
        .toList();
    await _box.deleteAll(keysToDelete);

    for (final remote in remoteCategories) {
      final remoteKey = _key(remote.id);
      if (!pendingKeys.contains(remoteKey)) {
        final clean = remote.copyWith(syncStatus: SyncStatus.synced);
        await _box.put(remoteKey, CategoryModel.fromEntity(clean).toLocalMap());
      }
    }
  }
}