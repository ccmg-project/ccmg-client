import '../../domain/entities/auth_entity.dart';
import '../../../user/data/models/user_model.dart';

class AuthModel extends AuthEntity {
  AuthModel({required super.user, required super.tokens});

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      user: UserModel.fromJson(json['user']),
      tokens: AuthTokensModel.fromJson(json['tokens']),
    );
  }
}

class AuthTokensModel extends AuthTokens {
  AuthTokensModel({
    required super.accessToken,
    required super.refreshToken,
    required super.expiresIn,
  });

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      expiresIn: json['expiresIn'] ?? 0,
    );
  }
}
