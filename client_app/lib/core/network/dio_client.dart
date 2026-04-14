import 'package:dio/dio.dart';
import 'package:client_app/config/app_config.dart';
import 'package:client_app/core/services/token_service.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Gắn access token vào header Authorization nếu có
          final accessToken = await TokenService.getAccessToken();
          if (accessToken != null) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // Bắt các mã lỗi như 401 Unauthorized để xử lý xóa token
          if (e.response?.statusCode == 401) {
            await TokenService.clearTokens();
            // TODO: Bắn event để redirect về màn hình Đăng Nhập
          }
          return handler.next(e);
        },
      ),
    );
  }
}
