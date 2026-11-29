import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/category_model.dart';

class CategoryRemoteDataSource {
  CategoryRemoteDataSource({required DioClient dioClient}) : _dio = dioClient.dio;

  final Dio _dio;

Future<List<CategoryModel>> getCategories() async {
    final response = await _dio.get(ApiConstants.categories);
    final data = response.data;

    if (data is List) {
      return data
          .where((item) => item is Map<String, dynamic>)
          .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (data is Map<String, dynamic> && data['items'] is List) {
      final itemsList = data['items'] as List;
      return itemsList
          .where((item) => item is Map<String, dynamic>)
          .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  Future<CategoryModel> createCategory({
    required String name,
    String? description,
  }) async {
    final model = CategoryModel(id: 0, name: name, description: description);
    final response = await _dio.post(
      ApiConstants.categories,
      data: model.toCreateJson(),
    );

    if (response.data is Map<String, dynamic>) {
      return CategoryModel.fromJson(response.data as Map<String, dynamic>);
    }

    return model;
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    final model = CategoryModel(id: id, name: name, description: description);
    await _dio.put(
      ApiConstants.categoryById(id),
      data: model.toUpdateJson(),
    );
  }

  Future<void> deleteCategory(int id) async {
    await _dio.delete(ApiConstants.categoryById(id));
  }
}