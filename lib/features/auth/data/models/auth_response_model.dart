import '../../domain/entities/user_entity.dart';

class AuthResponseModel {
  final String? token;
  final String? refreshToken;
  final String? email;

  const AuthResponseModel({
    this.token,
    this.refreshToken,
    this.email,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json, {String? fallbackEmail}) {
    final extractedToken = (json['token'] ??
            json['accessToken'] ??
            json['jwtToken'] ??
            json['access_token'])
        ?.toString();

    final extractedRefresh = (json['refreshToken'] ?? json['refresh_token'])?.toString();
    final extractedEmail = (json['email'] ?? json['userEmail'] ?? fallbackEmail)?.toString();

    return AuthResponseModel(
      token: extractedToken,
      refreshToken: extractedRefresh,
      email: extractedEmail,
    );
  }

  UserEntity toEntity(String fallbackEmail) {
    return UserEntity(
      email: (email != null && email!.isNotEmpty) ? email! : fallbackEmail,
      token: token,
      refreshToken: refreshToken,
    );
  }
}