# $dirs = @(
#     # Core: الشبكة، التخزين، الثوابت، الأخطاء، التوجيه، الـ Middleware
#     "lib/core/constants",
#     "lib/core/errors",
#     "lib/core/network",
#     "lib/core/storage",
#     "lib/core/routes",
#     "lib/core/middleware",

#     # Features -> Auth
#     "lib/features/auth/data/models",
#     "lib/features/auth/data/datasources",
#     "lib/features/auth/data/repositories",
#     "lib/features/auth/domain/entities",
#     "lib/features/auth/domain/repositories",
#     "lib/features/auth/domain/usecases",
#     "lib/features/auth/presentation/controllers",
#     "lib/features/auth/presentation/bindings",
#     "lib/features/auth/presentation/pages",
#     "lib/features/auth/presentation/widgets",

#     # Features -> Categories (/api/Categories)
#     "lib/features/categories/data/models",
#     "lib/features/categories/data/datasources",
#     "lib/features/categories/data/repositories",
#     "lib/features/categories/domain/entities",
#     "lib/features/categories/domain/repositories",
#     "lib/features/categories/domain/usecases",
#     "lib/features/categories/presentation/controllers",
#     "lib/features/categories/presentation/bindings",
#     "lib/features/categories/presentation/pages",
#     "lib/features/categories/presentation/widgets"
# )

# $files = @(
#     # Core
#     "lib/core/constants/api_constants.dart",
#     "lib/core/errors/api_error_handler.dart",
#     "lib/core/errors/failure.dart",
#     "lib/core/network/dio_client.dart",
#     "lib/core/network/auth_interceptor.dart",
#     "lib/core/storage/token_storage_service.dart",
#     "lib/core/routes/app_pages.dart",
#     "lib/core/routes/app_routes.dart",
#     "lib/core/middleware/auth_guard_middleware.dart",

#     # Auth Feature
#     "lib/features/auth/data/models/auth_response_model.dart",
#     "lib/features/auth/data/models/login_request_model.dart",
#     "lib/features/auth/data/models/register_request_model.dart",
#     "lib/features/auth/data/datasources/auth_remote_datasource.dart",
#     "lib/features/auth/data/repositories/auth_repository_impl.dart",
#     "lib/features/auth/domain/entities/user_entity.dart",
#     "lib/features/auth/domain/repositories/auth_repository.dart",
#     "lib/features/auth/domain/usecases/login_usecase.dart",
#     "lib/features/auth/domain/usecases/register_usecase.dart",
#     "lib/features/auth/domain/usecases/logout_usecase.dart",
#     "lib/features/auth/presentation/controllers/auth_controller.dart",
#     "lib/features/auth/presentation/bindings/auth_binding.dart",
#     "lib/features/auth/presentation/pages/login_page.dart",
#     "lib/features/auth/presentation/pages/register_page.dart",
#     "lib/features/auth/presentation/widgets/auth_text_field.dart",

#     # Categories Feature
#     "lib/features/categories/data/models/category_model.dart",
#     "lib/features/categories/data/datasources/category_remote_datasource.dart",
#     "lib/features/categories/data/repositories/category_repository_impl.dart",
#     "lib/features/categories/domain/entities/category_entity.dart",
#     "lib/features/categories/domain/repositories/category_repository.dart",
#     "lib/features/categories/domain/usecases/get_categories_usecase.dart",
#     "lib/features/categories/domain/usecases/create_category_usecase.dart",
#     "lib/features/categories/domain/usecases/update_category_usecase.dart",
#     "lib/features/categories/domain/usecases/delete_category_usecase.dart",
#     "lib/features/categories/presentation/controllers/category_controller.dart",
#     "lib/features/categories/presentation/bindings/category_binding.dart",
#     "lib/features/categories/presentation/pages/categories_page.dart",
#     "lib/features/categories/presentation/widgets/category_tile.dart",
#     "lib/features/categories/presentation/widgets/category_form_dialog.dart",

#     # Entry Point
#     "lib/main.dart"
# )

# foreach ($dir in $dirs) {
#     New-Item -ItemType Directory -Force -Path $dir | Out-Null
# }

# foreach ($file in $files) {
#     if (-not (Test-Path $file)) {
#         New-Item -ItemType File -Force -Path $file | Out-Null
#     }
# }

# Write-Host "Clean Architecture folder & file structure created successfully!" -ForegroundColor Green

$utf8Bom = New-Object System.Text.UTF8Encoding($true)

$newFiles = @{
  "lib/features/categories/data/models/sync_status.dart" = @'
// Offline-first synchronization states for local records
enum SyncStatus {
  synced,
  pendingCreate,
  pendingUpdate,
  pendingDelete;

  String toValue() => name;

  static SyncStatus fromValue(String? value) {
    return SyncStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => SyncStatus.synced,
    );
  }
}
'@;

  "lib/features/categories/data/datasources/category_local_source.dart" = @'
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
'@;

  "lib/features/categories/data/datasources/drift/app_database.dart" = @'
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// Drift SQLite table definition for categories
class CategoriesTable extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [CategoriesTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'categories_offline.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
'@;

  "lib/features/categories/data/datasources/drift/drift_category_local_source.dart" = @'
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
'@;

  "lib/features/categories/data/datasources/hive/hive_category_local_source.dart" = @'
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
'@;

  "lib/core/services/network_service.dart" = @'
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

// Monitors connectivity_plus and performs a real HTTP HEAD health check against the server
class NetworkService extends GetxService {
  NetworkService({
    String healthCheckUrl = 'http://flutter-api-1.runasp.net/api/Categories',
    Dio? dio,
    Connectivity? connectivity,
  })  : _healthCheckUrl = healthCheckUrl,
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 4),
                receiveTimeout: const Duration(seconds: 4),
              ),
            ),
        _connectivity = connectivity ?? Connectivity();

  final String _healthCheckUrl;
  final Dio _dio;
  final Connectivity _connectivity;

  final isOnline = false.obs;
  final isChecking = false.obs;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _periodicTimer;

  @override
  void onInit() {
    super.onInit();
    checkConnectivityAndServer();

    _subscription = _connectivity.onConnectivityChanged.listen((_) {
      checkConnectivityAndServer();
    });

    _periodicTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      checkConnectivityAndServer();
    });
  }

  Future<bool> checkConnectivityAndServer() async {
    if (isChecking.value) return isOnline.value;
    isChecking.value = true;

    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface =
          results.any((r) => r != ConnectivityResult.none);

      if (!hasInterface) {
        isOnline.value = false;
        return false;
      }

      final response = await _dio.head(_healthCheckUrl);
      final reachable =
          (response.statusCode ?? 500) >= 200 && (response.statusCode ?? 500) < 500;
      isOnline.value = reachable;
      return reachable;
    } catch (_) {
      isOnline.value = false;
      return false;
    } finally {
      isChecking.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _periodicTimer?.cancel();
    super.onClose();
  }
}
'@;

  "lib/core/widgets/global_connection_banner.dart" = @'
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/network_service.dart';

// Global top banner displayed via GetMaterialApp.builder when offline
class GlobalConnectionBanner extends StatelessWidget {
  const GlobalConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final networkService = Get.find<NetworkService>();

    return Obx(() {
      if (networkService.isOnline.value) {
        return const SizedBox.shrink();
      }

      return Material(
        color: Colors.red.shade800,
        child: SafeArea(
          bottom: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.wifi_off, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Offline mode - changes are saved locally and synced automatically',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
'@;

  "lib/features/categories/presentation/widgets/category_sync_badge.dart" = @'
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
'@;

  "lib/features/categories/presentation/widgets/sync_stats_bar.dart" = @'
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/categories_controller.dart';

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
'@;

  "lib/features/categories/presentation/widgets/dual_delete_dialog.dart" = @'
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
'@
}

foreach ($entry in $newFiles.GetEnumerator()) {
  $fullPath = Join-Path (Get-Location) $entry.Key
  $dir = Split-Path -Parent $fullPath
  if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
  }
  [System.IO.File]::WriteAllText($fullPath, $entry.Value, $utf8Bom)
  Write-Host "Wrote UTF-8 BOM: $($entry.Key)" -ForegroundColor Green
}