class RegisterRequestModel {
  final String fullName;
  final String email;
  final String password;

  const RegisterRequestModel({
    required this.fullName,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
      };
}