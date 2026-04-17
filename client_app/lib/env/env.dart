// Trigger rebuild
import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '../.env')
abstract class Env {
  @EnviedField(varName: 'VITE_API_BASE_URL')
  static const String apiBaseUrl = _Env.apiBaseUrl;

  @EnviedField(varName: 'VITE_API_AI_URL')
  static const String aiUrl = _Env.aiUrl;

  @EnviedField(varName: 'VITE_FIREBASE_API_KEY', obfuscate: true)
  static final String firebaseApiKey = _Env.firebaseApiKey;

// Bạn có thể thêm các biến khác tương tự ở đây
}