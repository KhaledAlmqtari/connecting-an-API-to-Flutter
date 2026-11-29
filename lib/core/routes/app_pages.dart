import 'package:get/get.dart';
import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/categories/presentation/bindings/category_binding.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../middleware/auth_guard_middleware.dart';
import '../storage/token_storage_service.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static String get initialRoute {
    final tokenStorage = Get.find<TokenStorageService>();
    return tokenStorage.hasValidToken() ? AppRoutes.categories : AppRoutes.login;
  }

  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
      middlewares: [
        AuthGuardMiddleware(tokenStorage: Get.find<TokenStorageService>()),
      ],
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: AuthBinding(),
      middlewares: [
        AuthGuardMiddleware(tokenStorage: Get.find<TokenStorageService>()),
      ],
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesPage(),
      binding: CategoryBinding(),
      middlewares: [
        AuthGuardMiddleware(tokenStorage: Get.find<TokenStorageService>()),
      ],
    ),
  ];
}