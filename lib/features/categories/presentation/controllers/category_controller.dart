import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/usecases/create_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';

class CategoryController extends GetxController {
  CategoryController({
    required GetCategoriesUseCase getCategoriesUseCase,
    required CreateCategoryUseCase createCategoryUseCase,
    required UpdateCategoryUseCase updateCategoryUseCase,
    required DeleteCategoryUseCase deleteCategoryUseCase,
  })  : _getCategoriesUseCase = getCategoriesUseCase,
        _createCategoryUseCase = createCategoryUseCase,
        _updateCategoryUseCase = updateCategoryUseCase,
        _deleteCategoryUseCase = deleteCategoryUseCase;

  final GetCategoriesUseCase _getCategoriesUseCase;
  final CreateCategoryUseCase _createCategoryUseCase;
  final UpdateCategoryUseCase _updateCategoryUseCase;
  final DeleteCategoryUseCase _deleteCategoryUseCase;

  final categories = <CategoryEntity>[].obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories({bool showFullLoader = true}) async {
    if (showFullLoader) {
      isLoading.value = true;
    }
    errorMessage.value = '';

    final result = await _getCategoriesUseCase();

    if (showFullLoader) {
      isLoading.value = false;
    }

    if (result.failure != null) {
      errorMessage.value = result.failure!.message;
      return;
    }

    categories.assignAll(result.categories ?? []);
  }

  Future<bool> addCategory({
    required String name,
    String? description,
  }) async {
    if (isSubmitting.value) return false;

    isSubmitting.value = true;
    final result = await _createCategoryUseCase(
      name: name,
      description: description,
    );
    isSubmitting.value = false;

    if (result.failure != null) {
      Get.snackbar(
        'تعذر إضافة القسم',
        result.failure!.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return false;
    }

    await fetchCategories(showFullLoader: false);
    Get.snackbar(
      'تمت الإضافة',
      'تم إضافة القسم بنجاح.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
    return true;
  }

  Future<bool> editCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    if (isSubmitting.value) return false;

    isSubmitting.value = true;
    final result = await _updateCategoryUseCase(
      id: id,
      name: name,
      description: description,
    );
    isSubmitting.value = false;

    if (result.failure != null) {
      Get.snackbar(
        'تعذر تعديل القسم',
        result.failure!.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return false;
    }

    await fetchCategories(showFullLoader: false);
    Get.snackbar(
      'تم التعديل',
      'تم تحديث بيانات القسم بنجاح.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
    return true;
  }

  Future<void> removeCategory(CategoryEntity category) async {
    final result = await _deleteCategoryUseCase(category.id);

    if (result.failure != null) {
      Get.snackbar(
        'تعذر حذف القسم',
        result.failure!.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    categories.removeWhere((item) => item.id == category.id);
    Get.snackbar(
      'تم الحذف',
      'تم حذف القسم "${category.name}".',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
  }
}