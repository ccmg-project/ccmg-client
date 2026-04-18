import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '../.env', obfuscate: true)
abstract class Env {
  @EnviedField(varName: 'APP_ID')
  static final String appId = _Env.appId;

  @EnviedField(varName: 'ZMP_TOKEN')
  static final String zmpToken = _Env.zmpToken;

  @EnviedField(varName: 'VITE_API_UPLOAD_KEY')
  static final String apiUploadKey = _Env.apiUploadKey;

  @EnviedField(varName: 'VITE_API_BASE_URL')
  static final String apiBaseUrl = _Env.apiBaseUrl;

  @EnviedField(varName: 'VITE_API_AI_URL')
  static final String aiUrl = _Env.aiUrl;

  @EnviedField(varName: 'VITE_ENABLE_AUTH_LOGGING')
  static final String enableAuthLogging = _Env.enableAuthLogging;
}