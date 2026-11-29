$dirs = @(
    # Core: الشبكة، التخزين، الثوابت، الأخطاء، التوجيه، الـ Middleware
    "lib/core/constants",
    "lib/core/errors",
    "lib/core/network",
    "lib/core/storage",
    "lib/core/routes",
    "lib/core/middleware",

    # Features -> Auth
    "lib/features/auth/data/models",
    "lib/features/auth/data/datasources",
    "lib/features/auth/data/repositories",
    "lib/features/auth/domain/entities",
    "lib/features/auth/domain/repositories",
    "lib/features/auth/domain/usecases",
    "lib/features/auth/presentation/controllers",
    "lib/features/auth/presentation/bindings",
    "lib/features/auth/presentation/pages",
    "lib/features/auth/presentation/widgets",

    # Features -> Categories (/api/Categories)
    "lib/features/categories/data/models",
    "lib/features/categories/data/datasources",
    "lib/features/categories/data/repositories",
    "lib/features/categories/domain/entities",
    "lib/features/categories/domain/repositories",
    "lib/features/categories/domain/usecases",
    "lib/features/categories/presentation/controllers",
    "lib/features/categories/presentation/bindings",
    "lib/features/categories/presentation/pages",
    "lib/features/categories/presentation/widgets"
)

$files = @(
    # Core
    "lib/core/constants/api_constants.dart",
    "lib/core/errors/api_error_handler.dart",
    "lib/core/errors/failure.dart",
    "lib/core/network/dio_client.dart",
    "lib/core/network/auth_interceptor.dart",
    "lib/core/storage/token_storage_service.dart",
    "lib/core/routes/app_pages.dart",
    "lib/core/routes/app_routes.dart",
    "lib/core/middleware/auth_guard_middleware.dart",

    # Auth Feature
    "lib/features/auth/data/models/auth_response_model.dart",
    "lib/features/auth/data/models/login_request_model.dart",
    "lib/features/auth/data/models/register_request_model.dart",
    "lib/features/auth/data/datasources/auth_remote_datasource.dart",
    "lib/features/auth/data/repositories/auth_repository_impl.dart",
    "lib/features/auth/domain/entities/user_entity.dart",
    "lib/features/auth/domain/repositories/auth_repository.dart",
    "lib/features/auth/domain/usecases/login_usecase.dart",
    "lib/features/auth/domain/usecases/register_usecase.dart",
    "lib/features/auth/domain/usecases/logout_usecase.dart",
    "lib/features/auth/presentation/controllers/auth_controller.dart",
    "lib/features/auth/presentation/bindings/auth_binding.dart",
    "lib/features/auth/presentation/pages/login_page.dart",
    "lib/features/auth/presentation/pages/register_page.dart",
    "lib/features/auth/presentation/widgets/auth_text_field.dart",

    # Categories Feature
    "lib/features/categories/data/models/category_model.dart",
    "lib/features/categories/data/datasources/category_remote_datasource.dart",
    "lib/features/categories/data/repositories/category_repository_impl.dart",
    "lib/features/categories/domain/entities/category_entity.dart",
    "lib/features/categories/domain/repositories/category_repository.dart",
    "lib/features/categories/domain/usecases/get_categories_usecase.dart",
    "lib/features/categories/domain/usecases/create_category_usecase.dart",
    "lib/features/categories/domain/usecases/update_category_usecase.dart",
    "lib/features/categories/domain/usecases/delete_category_usecase.dart",
    "lib/features/categories/presentation/controllers/category_controller.dart",
    "lib/features/categories/presentation/bindings/category_binding.dart",
    "lib/features/categories/presentation/pages/categories_page.dart",
    "lib/features/categories/presentation/widgets/category_tile.dart",
    "lib/features/categories/presentation/widgets/category_form_dialog.dart",

    # Entry Point
    "lib/main.dart"
)

foreach ($dir in $dirs) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

foreach ($file in $files) {
    if (-not (Test-Path $file)) {
        New-Item -ItemType File -Force -Path $file | Out-Null
    }
}

Write-Host "Clean Architecture folder & file structure created successfully!" -ForegroundColor Green