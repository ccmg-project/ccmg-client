import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:client_app/config/app_config.dart';

class SocialAuthResponse {
  final String id;
  final String email;
  final String name;
  final String? avatar;
  final String provider;
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  SocialAuthResponse({
    required this.id,
    required this.email,
    required this.name,
    this.avatar,
    required this.provider,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  factory SocialAuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final user = data['user'] as Map<String, dynamic>;
    final tokens = data['tokens'] as Map<String, dynamic>;
    return SocialAuthResponse(
      id: user['id'] as String,
      email: user['email'] as String,
      name: user['name'] as String,
      avatar: user['avatar'] as String?,
      provider: user['provider'] as String,
      accessToken: tokens['accessToken'] as String,
      refreshToken: tokens['refreshToken'] as String,
      expiresIn: tokens['expiresIn'] as int,
    );
  }
}

class SocialAuthService {
  Future<SocialAuthResponse> socialLogin({
    required String provider,
    required String token,
    String? name,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/v1/auth/social-login');
    final body = <String, dynamic>{
      'provider': provider,
      'token': token,
      if (name != null && name.isNotEmpty) 'name': name,
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return SocialAuthResponse.fromJson(json);
    }

    throw Exception(
      json['message'] ?? 'Social login failed (${response.statusCode})',
    );
  }
}
