import 'package:drift/drift.dart';
import '../../../domain/entities/category_entity.dart';
import '../../models/sync_status.dart';
import '../category_local_source.dart';
import 'app_database.dart';

// Drift (SQLite) implementation of CategoryLocalSource
class DriftCategoryLocalSource implements CategoryLocalSource {
  DriftCategoryLocalSource(this._db);

  final AppDatabase _db;

  CategoryEntity _mapRowToEntity(CategoriesTableData row) {
    return CategoryEntity(
      id: row.id,
      name: row.name,
      description: row.description,
      syncStatus: SyncStatus.fromValue(row.syncStatus),
    );
  }

  CategoriesTableCompanion _mapEntityToCompanion(CategoryEntity category) {
    return CategoriesTableCompanion(
      id: Value(category.id),
      name: Value(category.name),
      description: Value(category.description),
      syncStatus: Value(category.syncStatus.toValue()),
    );
  }

  @override
  Future<List<CategoryEntity>> getAllCategories() async {
    final rows = await (_db.select(_db.categoriesTable)
          ..where((tbl) => tbl.syncStatus.equals(SyncStatus.pendingDelete.toValue()).not()))
        .get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<List<CategoryEntity>> getPendingCategories() async {
    final rows = await (_db.select(_db.categoriesTable)
          ..where(
            (tbl) => tbl.syncStatus.isIn([
              SyncStatus.pendingCreate.toValue(),
              SyncStatus.pendingUpdate.toValue(),
              SyncStatus.pendingDelete.toValue(),
            ]),
          ))
        .get();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<CategoryEntity?> getById(int id) async {
    final row = await (_db.select(_db.categoriesTable)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapRowToEntity(row);
  }

  @override
  Future<void> upsertCategory(CategoryEntity category) async {
    await _db.into(_db.categoriesTable).insertOnConflictUpdate(
          _mapEntityToCompanion(category),
        );
  }

  @override
  Future<void> markAsSynced({
    required int oldId,
    required CategoryEntity syncedCategory,
  }) async {
    await _db.transaction(() async {
      if (oldId != syncedCategory.id) {
        await (_db.delete(_db.categoriesTable)
              ..where((tbl) => tbl.id.equals(oldId)))
            .go();
      }
      await _db.into(_db.categoriesTable).insertOnConflictUpdate(
            _mapEntityToCompanion(
              syncedCategory.copyWith(syncStatus: SyncStatus.synced),
            ),
          );
    });
  }

  @override
  Future<void> removeLocalOnly(int id) async {
    await (_db.delete(_db.categoriesTable)..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  @override
  Future<void> deletePermanently(int id) async {
    await (_db.delete(_db.categoriesTable)..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  @override
  Future<void> mergeRemoteCategories(List<CategoryEntity> remoteCategories) async {
    await _db.transaction(() async {
      final pending = await getPendingCategories();
      final pendingIds = pending.map((e) => e.id).toSet();

      final allLocal = await (_db.select(_db.categoriesTable)).get();
      for (final localRow in allLocal) {
        if (!pendingIds.contains(localRow.id)) {
          await (_db.delete(_db.categoriesTable)
                ..where((tbl) => tbl.id.equals(localRow.id)))
              .go();
        }
      }

      for (final remote in remoteCategories) {
        if (!pendingIds.contains(remote.id)) {
          await _db.into(_db.categoriesTable).insertOnConflictUpdate(
                _mapEntityToCompanion(
                  remote.copyWith(syncStatus: SyncStatus.synced),
                ),
              );
        }
      }
    });
  }
}