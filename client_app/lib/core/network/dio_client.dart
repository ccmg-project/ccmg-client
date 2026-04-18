import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:client_app/env/env.dart';

import '../token_service.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    String baseUrl = Env.apiBaseUrl;
    
    // ÉP BUỘC ĐỊA CHỈ CHUẨN ĐỂ CHẠY ĐƯỢC NGAY (Vì địa chỉ trong .env đang sai)
    if (Platform.isAndroid) {
      baseUrl = "http://10.0.2.2:8001"; 
      debugPrint("🚀 [DioClient] ĐÃ ÉP ĐỊA CHỈ KẾT NỐI CHUẨN: $baseUrl");
    }

    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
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
        onResponse: (response, handler) {
          final data = response.data;
          if (data is Map<String, dynamic>) {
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