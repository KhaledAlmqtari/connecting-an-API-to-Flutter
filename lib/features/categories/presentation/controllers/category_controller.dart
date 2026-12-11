import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/network_service.dart';
import '../../data/datasources/category_local_source.dart';
import '../../data/models/sync_status.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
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
    CategoryRepository? repository,
    CategoryLocalSource? localSource,
    NetworkService? networkService,
  })  : _getCategoriesUseCase = getCategoriesUseCase,
        _createCategoryUseCase = createCategoryUseCase,
        _updateCategoryUseCase = updateCategoryUseCase,
        _deleteCategoryUseCase = deleteCategoryUseCase,
        _repository = repository ?? Get.find<CategoryRepository>(),
        _localSource = localSource ?? Get.find<CategoryLocalSource>(),
        _networkService = networkService ?? Get.find<NetworkService>();

  final GetCategoriesUseCase _getCategoriesUseCase;
  final CreateCategoryUseCase _createCategoryUseCase;
  final UpdateCategoryUseCase _updateCategoryUseCase;
  final DeleteCategoryUseCase _deleteCategoryUseCase;
  final CategoryRepository _repository;
  final CategoryLocalSource _localSource;
  final NetworkService _networkService;

  final categories = <CategoryEntity>[].obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final isSyncing = false.obs;
  final errorMessage = ''.obs;

  int get syncedCount =>
      categories.where((c) => c.syncStatus == SyncStatus.synced).length;

  int get pendingCount => categories
      .where((c) =>
          c.syncStatus == SyncStatus.pendingCreate ||
          c.syncStatus == SyncStatus.pendingUpdate ||
          c.syncStatus == SyncStatus.pendingDelete)
      .length;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();

    // تفعيل المزامنة التلقائية فور عودة الاتصال الفعلي بالخادم
    ever(_networkService.isOnline, (bool online) {
      if (online) {
        syncCategories(showFeedback: false);
      }
    });
  }

  Future<void> _reloadLocalOnly() async {
    final local = await _localSource.getAllCategories();
    categories.assignAll(local);
  }

  Future<void> fetchCategories({bool showFullLoader = true}) async {
    if (showFullLoader) {
      isLoading.value = true;
    }
    errorMessage.value = '';

    // عرض البيانات المحلية فوراً دون انتظار الشبكة
    await _reloadLocalOnly();

    final result = await _getCategoriesUseCase();

    if (showFullLoader) {
      isLoading.value = false;
    }

    if (result.failure != null && categories.isEmpty) {
      errorMessage.value = result.failure!.message;
      return;
    }

    if (result.categories != null) {
      categories.assignAll(result.categories!);
    }
  }

  Future<void> syncCategories({bool showFeedback = true}) async {
    if (isSyncing.value) return;
    isSyncing.value = true;

    final result = await _repository.syncCategories();
    await _reloadLocalOnly();
    isSyncing.value = false;

    if (!showFeedback) return;

    if (result.failure != null) {
      Get.snackbar(
        'تنبيه المزامنة',
        result.failure!.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
      return;
    }

    Get.snackbar(
      'تمت المزامنة',
      'تمت مزامنة البيانات مع السيرفر بنجاح.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.shade700,
      colorText: Colors.white,
    );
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

    await _reloadLocalOnly();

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

    Get.snackbar(
      'تمت الإضافة',
      _networkService.isOnline.value
          ? 'تم إضافة القسم ومزامنته.'
          : 'تم حفظ القسم محلياً وسيُرفع عند عودة الاتصال.',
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

    await _reloadLocalOnly();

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

    Get.snackbar(
      'تم التعديل',
      _networkService.isOnline.value
          ? 'تم تحديث بيانات القسم ومزامنتها.'
          : 'تم حفظ التعديل محلياً بانتظار المزامنة.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
    return true;
  }

  // خيار 1 في الحذف المزدوج: إزالة من الهاتف فقط
  Future<void> removeFromDeviceOnly(CategoryEntity category) async {
    final result = await _repository.removeFromDeviceOnly(category.id);
    if (result.failure != null) {
      Get.snackbar(
        'تعذرت الإزالة',
        result.failure!.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    categories.removeWhere((item) => item.id == category.id);
    Get.snackbar(
      'تمت الإزالة من الهاتف',
      'تمت إزالة "${category.name}" من الهاتف فقط.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.grey.shade800,
      colorText: Colors.white,
    );
  }

  // خيار 2 في الحذف المزدوج: حذف نهائي (من الهاتف والسيرفر)
  Future<void> removeCategory(CategoryEntity category) async {
    final result = await _deleteCategoryUseCase(category.id);
    await _reloadLocalOnly();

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

    Get.snackbar(
      'حذف نهائي',
      _networkService.isOnline.value
          ? 'تم حذف القسم "${category.name}" نهائياً.'
          : 'تمت جدولة حذف "${category.name}" نهائياً عند عودة الاتصال.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
  }
}