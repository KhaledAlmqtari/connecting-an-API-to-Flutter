class UserEntity {
  final String email;
  final String? token;
  final String? refreshToken;

  const UserEntity({
    required this.email,
    this.token,
    this.refreshToken,
  });
}