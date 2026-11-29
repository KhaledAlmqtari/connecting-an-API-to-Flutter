import 'package:get/get.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/create_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';
import '../controllers/category_controller.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    final dioClient = Get.find<DioClient>();

    Get.lazyPut<CategoryRemoteDataSource>(
      () => CategoryRemoteDataSource(dioClient: dioClient),
    );

    Get.lazyPut<CategoryRepository>(
      () => CategoryRepositoryImpl(
        remoteDataSource: Get.find<CategoryRemoteDataSource>(),
      ),
    );

    Get.lazyPut(() => GetCategoriesUseCase(Get.find<CategoryRepository>()));
    Get.lazyPut(() => CreateCategoryUseCase(Get.find<CategoryRepository>()));
    Get.lazyPut(() => UpdateCategoryUseCase(Get.find<CategoryRepository>()));
    Get.lazyPut(() => DeleteCategoryUseCase(Get.find<CategoryRepository>()));

    Get.lazyPut(
      () => CategoryController(
        getCategoriesUseCase: Get.find<GetCategoriesUseCase>(),
        createCategoryUseCase: Get.find<CreateCategoryUseCase>(),
        updateCategoryUseCase: Get.find<UpdateCategoryUseCase>(),
        deleteCategoryUseCase: Get.find<DeleteCategoryUseCase>(),
      ),
    );
  }
}