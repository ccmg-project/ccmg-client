import 'package:dio/dio.dart';
import 'package:client_app/env/env.dart';

import '../token_service.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // CHỈ gắn access token nếu request gửi tới API của mình
          if (options.path.contains(Env.apiBaseUrl) ||
              !options.path.startsWith('http')) {
            final accessToken = await TokenService.getAccessToken();
            if (accessToken != null) {
              options.headers['Authorization'] = 'Bearer $accessToken';
            }
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          final data = response.data;
          if (data is Map<String, dynamic>) {
            if (data.containsKey('success')) {
              if (data['success'] == true) {
                response.data = data['data']; // Bóc tách thẳng payload
                return handler.next(response);
              } else {
                // Ném lỗi DioException mang theo message từ API
                return handler.reject(
                  DioException(
                    requestOptions: response.requestOptions,
                    response: response,
                    type: DioExceptionType.badResponse,
                    error: data['message'] ?? 'Lỗi không xác định',
                  ),
                );
              }
            }
            // Nếu không có trường 'success' (endpoint không dùng ApiResponse), cho phép trả về data gốc
          }
          return handler.next(response);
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
