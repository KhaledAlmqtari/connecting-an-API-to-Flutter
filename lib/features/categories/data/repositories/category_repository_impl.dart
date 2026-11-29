import 'package:dio/dio.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({required CategoryRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final CategoryRemoteDataSource _remoteDataSource;

  @override
  Future<({List<CategoryEntity>? categories, Failure? failure})> getCategories() async {
    try {
      final models = await _remoteDataSource.getCategories();
      final entities = models.map((m) => m.toEntity()).toList();
      return (categories: entities, failure: null);
    } on DioException catch (e) {
      return (categories: null, failure: ApiErrorHandler.handleDioException(e));
    } catch (_) {
      return (
        categories: null,
        failure: const Failure(message: 'حدث خطأ غير متوقع أثناء جلب الأقسام.'),
      );
    }
  }

  @override
  Future<({CategoryEntity? category, Failure? failure})> createCategory({
    required String name,
    String? description,
  }) async {
    try {
      final created = await _remoteDataSource.createCategory(
        name: name,
        description: description,
      );
      return (category: created.toEntity(), failure: null);
    } on DioException catch (e) {
      return (category: null, failure: ApiErrorHandler.handleDioException(e));
    } catch (_) {
      return (
        category: null,
        failure: const Failure(message: 'حدث خطأ غير متوقع أثناء إضافة القسم.'),
      );
    }
  }

  @override
  Future<({bool success, Failure? failure})> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    try {
      await _remoteDataSource.updateCategory(
        id: id,
        name: name,
        description: description,
      );
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: ApiErrorHandler.handleDioException(e));
    } catch (_) {
      return (
        success: false,
        failure: const Failure(message: 'حدث خطأ غير متوقع أثناء تعديل القسم.'),
      );
    }
  }

  @override
  Future<({bool success, Failure? failure})> deleteCategory(int id) async {
    try {
      await _remoteDataSource.deleteCategory(id);
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: ApiErrorHandler.handleDioException(e));
    } catch (_) {
      return (
        success: false,
        failure: const Failure(message: 'حدث خطأ غير متوقع أثناء حذف القسم.'),
      );
    }
  }
}