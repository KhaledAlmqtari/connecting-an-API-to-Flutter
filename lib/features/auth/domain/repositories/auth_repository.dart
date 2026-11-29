import '../../../../core/errors/failure.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<({UserEntity? user, Failure? failure})> login({
    required String email,
    required String password,
  });

  Future<({UserEntity? user, Failure? failure})> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> logout();
}