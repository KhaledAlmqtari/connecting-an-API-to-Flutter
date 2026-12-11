import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../../auth/data/datasources/auth_remote_datasource.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/domain/usecases/login_usecase.dart';
import '../../../auth/domain/usecases/logout_usecase.dart';
import '../../../auth/domain/usecases/register_usecase.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/category_entity.dart';
import '../controllers/category_controller.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/category_sync_badge.dart';
import '../widgets/category_tile.dart';
import '../widgets/dual_delete_dialog.dart';
import '../widgets/sync_stats_bar.dart';

class CategoriesPage extends GetView<CategoryController> {
  const CategoriesPage({super.key});

  AuthController _resolveAuthController() {
    if (Get.isRegistered<AuthController>()) {
      return Get.find<AuthController>();
    }
    final tokenStorage = Get.find<TokenStorageService>();
    final dioClient = Get.find<DioClient>();
    final repo = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSource(dioClient: dioClient),
      tokenStorage: tokenStorage,
    );
    return Get.put(
      AuthController(
        loginUseCase: LoginUseCase(repo),
        registerUseCase: RegisterUseCase(repo),
        logoutUseCase: LogoutUseCase(repo),
        tokenStorage: tokenStorage,
      ),
    );
  }

  void _openFormDialog({CategoryEntity? category}) {
    Get.dialog(CategoryFormDialog(category: category));
  }

  void _confirmDelete(CategoryEntity category) {
    Get.dialog(
      DualDeleteDialog(
        category: category,
        onRemoveLocalOnly: () => controller.removeFromDeviceOnly(category),
        onDeletePermanently: () => controller.removeCategory(category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokenStorage = Get.find<TokenStorageService>();
    final email = tokenStorage.getUserEmail();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الأقسام'),
            if (email != null && email.isNotEmpty)
              Text(
                email,
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
            onPressed: () => _resolveAuthController().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFormDialog(),
        tooltip: 'إضافة قسم',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const SyncStatsBar(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.value.isNotEmpty &&
                  controller.categories.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () =>
                      controller.fetchCategories(showFullLoader: false),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 120),
                      const Icon(Icons.error_outline,
                          size: 56, color: Colors.red),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.fetchCategories(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.categories.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () =>
                      controller.fetchCategories(showFullLoader: false),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 140),
                      Icon(Icons.category_outlined,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Center(
                        child: Text(
                          'لا توجد أقسام حالياً، أضف قسماً جديداً أو اسحب للتحديث.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.syncCategories(showFeedback: true),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 8, bottom: 88),
                  itemCount: controller.categories.length,
                  itemBuilder: (context, index) {
                    final item = controller.categories[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 16, top: 4),
                          child: CategorySyncBadge(
                            status: item.syncStatus,
                            isSyncing: controller.isSyncing.value,
                          ),
                        ),
                        CategoryTile(
                          category: item,
                          onEdit: () => _openFormDialog(category: item),
                          onDelete: () => _confirmDelete(item),
                        ),
                      ],
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}