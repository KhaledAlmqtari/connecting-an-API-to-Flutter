import 'package:get_storage/get_storage.dart';

class TokenStorageService {
  TokenStorageService({GetStorage? box}) : _box = box ?? GetStorage();

  final GetStorage _box;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userEmailKey = 'user_email';

  Future<void> saveAuthData({
    required String accessToken,
    String? refreshToken,
    String? userEmail,
  }) async {
    await _box.write(_accessTokenKey, accessToken);
    if (refreshToken != null) {
      await _box.write(_refreshTokenKey, refreshToken);
    }
    if (userEmail != null) {
      await _box.write(_userEmailKey, userEmail);
    }
  }

  String? getAccessToken() => _box.read<String>(_accessTokenKey);

  String? getRefreshToken() => _box.read<String>(_refreshTokenKey);

  String? getUserEmail() => _box.read<String>(_userEmailKey);

  bool hasValidToken() {
    final token = getAccessToken();
    return token != null && token.trim().isNotEmpty;
  }

  Future<void> clearAuthData() async {
    await _box.remove(_accessTokenKey);
    await _box.remove(_refreshTokenKey);
    await _box.remove(_userEmailKey);
  }
}