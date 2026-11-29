import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_response_model.dart';
import '../models/login_request_model.dart';
import '../models/register_request_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({required DioClient dioClient}) : _dio = dioClient.dio;

  final Dio _dio;

  Future<AuthResponseModel> login(LoginRequestModel request) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: request.toJson(),
    );

    if (response.data is Map<String, dynamic>) {
      return AuthResponseModel.fromJson(
        response.data as Map<String, dynamic>,
        fallbackEmail: request.email,
      );
    }

    return AuthResponseModel(
      token: response.data?.toString(),
      email: request.email,
    );
  }

  Future<AuthResponseModel> register(RegisterRequestModel request) async {
    final response = await _dio.post(
      ApiConstants.register,
      data: request.toJson(),
    );

    if (response.data is Map<String, dynamic>) {
      return AuthResponseModel.fromJson(
        response.data as Map<String, dynamic>,
        fallbackEmail: request.email,
      );
    }

    return AuthResponseModel(email: request.email);
  }
}