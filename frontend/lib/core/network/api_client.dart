import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:frontend/core/network/api_endpoints.dart';
import 'package:frontend/core/storage/token_storage.dart';

class ApiClient {
  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = TokenStorage.token;

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          if (kDebugMode) {
            debugPrint('''
========== API REQUEST ==========
METHOD: ${options.method}
URL: ${options.uri}
HEADERS: ${options.headers}
BODY: ${options.data}
=================================
''');
          }

          handler.next(options);
        },

        onResponse: (response, handler) {
          if (kDebugMode) {
            debugPrint('''
========== API RESPONSE ==========
STATUS CODE: ${response.statusCode}
URL: ${response.requestOptions.uri}
DATA: ${response.data}
==================================
''');
          }

          handler.next(response);
        },

        onError: (error, handler) {
          if (kDebugMode) {
            debugPrint('''
========== API ERROR ==========
URL: ${error.requestOptions.uri}
METHOD: ${error.requestOptions.method}
STATUS CODE: ${error.response?.statusCode}
ERROR TYPE: ${error.type}
MESSAGE: ${error.message}
RESPONSE: ${error.response?.data}
===============================
''');
          }

          handler.next(error);
        },
      ),
    );
  }
}
