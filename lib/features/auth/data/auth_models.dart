class RegisterRequestModel {
  final String fullName;
  final String email;
  final String password;
  final String role;

  RegisterRequestModel({
    required this.fullName,
    required this.email,
    required this.password,
    this.role = 'Admin',
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        'role': role,
      };
}

class LoginRequestModel {
  final String email;
  final String password;

  LoginRequestModel({required this.email, required this.password});

  Map<String, dynamic> toJson() => {
        'email': email.trim(),
        'password': password,
      };
}

class AuthResponseModel {
  final String token;
  final String expiresAt;
  final int userId;
  final String fullName;
  final String email;
  final String role;

  AuthResponseModel({
    required this.token,
    required this.expiresAt,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token']?.toString() ?? '',
      expiresAt: json['expiresAt']?.toString() ?? '',
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}
