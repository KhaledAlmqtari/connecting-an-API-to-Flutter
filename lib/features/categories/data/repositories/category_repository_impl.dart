import 'package:dio/dio.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/network_service.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_source.dart';
import '../datasources/category_remote_datasource.dart';
import '../models/sync_status.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({
    required CategoryRemoteDataSource remoteDataSource,
    required CategoryLocalSource localSource,
    required NetworkService networkService,
  })  : _remoteDataSource = remoteDataSource,
        _localSource = localSource,
        _networkService = networkService;

  final CategoryRemoteDataSource _remoteDataSource;
  final CategoryLocalSource _localSource;
  final NetworkService _networkService;

  @override
  Future<({List<CategoryEntity>? categories, Failure? failure})>
      getCategories() async {
    try {
      // القراءة محلياً أولاً لضمان سرعة الاستجابة والعمل بدون إنترنت
      final localItems = await _localSource.getAllCategories();

      // إذا كان هناك اتصال بالخادم، نُزامن ثم نعيد القائمة المحدّثة
      if (await _networkService.checkConnectivityAndServer()) {
        await syncCategories();
        final updatedLocal = await _localSource.getAllCategories();
        return (categories: updatedLocal, failure: null);
      }

      return (categories: localItems, failure: null);
    } catch (_) {
      return (
        categories: null,
        failure: const Failure(message: 'تعذر تحميل الأقسام من التخزين المحلي.'),
      );
    }
  }

  @override
  Future<({CategoryEntity? category, Failure? failure})> createCategory({
    required String name,
    String? description,
  }) async {
    // 1. الحفظ محلياً أولاً بمعرّف سالب مؤقت وحالة pendingCreate
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final pendingEntity = CategoryEntity(
      id: tempId,
      name: name.trim(),
      description: description?.trim(),
      syncStatus: SyncStatus.pendingCreate,
    );

    await _localSource.upsertCategory(pendingEntity);

    // 2. إذا كان متصلاً، نحاول الإرسال فوراً مع Rollback عند أخطاء 4xx
    if (await _networkService.checkConnectivityAndServer()) {
      try {
        final createdModel = await _remoteDataSource.createCategory(
          name: pendingEntity.name,
          description: pendingEntity.description,
        );
        final syncedEntity = createdModel.toEntity().copyWith(
              syncStatus: SyncStatus.synced,
            );
        await _localSource.markAsSynced(
          oldId: tempId,
          syncedCategory: syncedEntity,
        );
        return (category: syncedEntity, failure: null);
      } on DioException catch (e) {
        final code = e.response?.statusCode ?? 0;
        if (code >= 400 && code < 500) {
          // Rollback عند رفض السيرفر الطلب بـ 4xx
          await _localSource.deletePermanently(tempId);
          return (
            category: null,
            failure: ApiErrorHandler.handleDioException(e),
          );
        }
      }
    }

    return (category: pendingEntity, failure: null);
  }

  @override
  Future<({bool success, Failure? failure})> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    final previous = await _localSource.getById(id);
    if (previous == null) {
      return (
        success: false,
        failure: const Failure(message: 'القسم غير موجود محلياً.'),
      );
    }

    final nextStatus = previous.syncStatus == SyncStatus.pendingCreate
        ? SyncStatus.pendingCreate
        : SyncStatus.pendingUpdate;

    final updatedLocal = previous.copyWith(
      name: name.trim(),
      description: description?.trim(),
      syncStatus: nextStatus,
    );

    // 1. حفظ التعديل محلياً أولاً
    await _localSource.upsertCategory(updatedLocal);

    // 2. إذا كان متصلاً ولم يكن العنصر pendingCreate فقط، نرفع التعديل مع Rollback عند 4xx
    if (nextStatus == SyncStatus.pendingUpdate &&
        await _networkService.checkConnectivityAndServer()) {
      try {
        await _remoteDataSource.updateCategory(
          id: id,
          name: updatedLocal.name,
          description: updatedLocal.description,
        );
        await _localSource.upsertCategory(
          updatedLocal.copyWith(syncStatus: SyncStatus.synced),
        );
      } on DioException catch (e) {
        final code = e.response?.statusCode ?? 0;
        if (code >= 400 && code < 500) {
          // Rollback إلى النسخة السابقة عند خطأ 4xx
          await _localSource.upsertCategory(previous);
          return (
            success: false,
            failure: ApiErrorHandler.handleDioException(e),
          );
        }
      }
    }

    return (success: true, failure: null);
  }

  @override
  Future<({bool success, Failure? failure})> deleteCategory(int id) async {
    final existing = await _localSource.getById(id);
    if (existing == null) {
      return (success: true, failure: null);
    }

    // إذا كان العنصر محلياً فقط ولم يُرفع بعد، نحذفه نهائياً من الجهاز
    if (existing.id < 0 || existing.syncStatus == SyncStatus.pendingCreate) {
      await _localSource.deletePermanently(id);
      return (success: true, failure: null);
    }

    // 1. تعليم العنصر محلياً بـ pendingDelete
    await _localSource.upsertCategory(
      existing.copyWith(syncStatus: SyncStatus.pendingDelete),
    );

    // 2. محاولة الحذف من السيرفر فوراً مع Rollback عند خطأ 4xx
    if (await _networkService.checkConnectivityAndServer()) {
      try {
        await _remoteDataSource.deleteCategory(id);
        await _localSource.deletePermanently(id);
      } on DioException catch (e) {
        final code = e.response?.statusCode ?? 0;
        if (code >= 400 && code < 500) {
          await _localSource.upsertCategory(existing);
          return (
            success: false,
            failure: ApiErrorHandler.handleDioException(e),
          );
        }
      }
    }

    return (success: true, failure: null);
  }

  @override
  Future<({bool success, Failure? failure})> removeFromDeviceOnly(int id) async {
    try {
      await _localSource.removeLocalOnly(id);
      return (success: true, failure: null);
    } catch (_) {
      return (
        success: false,
        failure: const Failure(message: 'تعذرت إزالة القسم من الهاتف.'),
      );
    }
  }

  @override
  Future<({bool success, Failure? failure})> syncCategories() async {
    if (!await _networkService.checkConnectivityAndServer()) {
      return (
        success: false,
        failure: const Failure(message: 'لا يوجد اتصال بالخادم حالياً.'),
      );
    }

    try {
      // المرحلة الأولى: Push Pending
      final pending = await _localSource.getPendingCategories();
      for (final item in pending) {
        try {
          if (item.syncStatus == SyncStatus.pendingCreate) {
            final created = await _remoteDataSource.createCategory(
              name: item.name,
              description: item.description,
            );
            await _localSource.markAsSynced(
              oldId: item.id,
              syncedCategory: created.toEntity().copyWith(
                    syncStatus: SyncStatus.synced,
                  ),
            );
          } else if (item.syncStatus == SyncStatus.pendingUpdate) {
            await _remoteDataSource.updateCategory(
              id: item.id,
              name: item.name,
              description: item.description,
            );
            await _localSource.upsertCategory(
              item.copyWith(syncStatus: SyncStatus.synced),
            );
          } else if (item.syncStatus == SyncStatus.pendingDelete) {
            await _remoteDataSource.deleteCategory(item.id);
            await _localSource.deletePermanently(item.id);
          }
        } on DioException catch (e) {
          final code = e.response?.statusCode ?? 0;
          if (code >= 400 && code < 500) {
            if (item.syncStatus == SyncStatus.pendingCreate) {
              await _localSource.deletePermanently(item.id);
            } else {
              await _localSource.upsertCategory(
                item.copyWith(syncStatus: SyncStatus.synced),
              );
            }
          }
        }
      }

      // المرحلة الثانية: Pull & Merge
      final remoteModels = await _remoteDataSource.getCategories();
      final remoteEntities = remoteModels
          .map((m) => m.toEntity().copyWith(syncStatus: SyncStatus.synced))
          .toList();
      await _localSource.mergeRemoteCategories(remoteEntities);

      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: ApiErrorHandler.handleDioException(e));
    } catch (_) {
      return (
        success: false,
        failure: const Failure(message: 'فشلت عملية المزامنة مع السيرفر.'),
      );
    }
  }
}