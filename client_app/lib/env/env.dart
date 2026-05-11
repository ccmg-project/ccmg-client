import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '../.env')
abstract class Env {
  @EnviedField(varName: 'APP_ID', obfuscate: true)
  static final String appId = _Env.appId;

  @EnviedField(varName: 'ZMP_TOKEN', obfuscate: true)
  static final String zmpToken = _Env.zmpToken;

  @EnviedField(varName: 'VITE_API_UPLOAD_KEY', obfuscate: true)
  static final String apiUploadKey = _Env.apiUploadKey;

  @EnviedField(varName: 'VITE_API_BASE_URL')
  static final String apiBaseUrl = _Env.apiBaseUrl;

  @EnviedField(varName: 'VITE_API_AI_URL', obfuscate: true)
  static final String aiUrl = _Env.aiUrl;

  @EnviedField(varName: 'VITE_ENABLE_AUTH_LOGGING', obfuscate: true)
  static final String enableAuthLogging = _Env.enableAuthLogging;

  @EnviedField(varName: 'GOOGLE_CLIENT_ID')
  static final String googleClientId = _Env.googleClientId;

  @EnviedField(varName: 'FACEBOOK_APP_ID', obfuscate: true)
  static final String facebookAppId = _Env.facebookAppId;

  @EnviedField(varName: 'FACEBOOK_APP_SECRET', obfuscate: true)
  static final String facebookAppSecret = _Env.facebookAppSecret;
}
