import 'package:dio/dio.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/login_request_model.dart';
import '../models/register_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorageService tokenStorage,
  })  : _remoteDataSource = remoteDataSource,
        _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorageService _tokenStorage;

  @override
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remoteDataSource.login(
        LoginRequestModel(email: email, password: password),
      );

      if (model.token != null && model.token!.trim().isNotEmpty) {
        await _tokenStorage.saveAuthData(
          accessToken: model.token!.trim(),
          refreshToken: model.refreshToken,
          userEmail: model.email ?? email.trim(),
        );
      }

      return (user: model.toEntity(email.trim()), failure: null);
    } on DioException catch (e) {
      return (user: null, failure: ApiErrorHandler.handleDioException(e));
    } catch (_) {
      return (
        user: null,
        failure: const Failure(message: 'حدث خطأ غير متوقع أثناء تسجيل الدخول.'),
      );
    }
  }

  @override
  Future<({UserEntity? user, Failure? failure})> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remoteDataSource.register(
        RegisterRequestModel(
          fullName: fullName,
          email: email,
          password: password,
        ),
      );

      if (model.token != null && model.token!.trim().isNotEmpty) {
        await _tokenStorage.saveAuthData(
          accessToken: model.token!.trim(),
          refreshToken: model.refreshToken,
          userEmail: model.email ?? email.trim(),
        );
      }

      return (user: model.toEntity(email.trim()), failure: null);
    } on DioException catch (e) {
      return (user: null, failure: ApiErrorHandler.handleDioException(e));
    } catch (_) {
      return (
        user: null,
        failure: const Failure(message: 'حدث خطأ غير متوقع أثناء إنشاء الحساب.'),
      );
    }
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearAuthData();
  }
}