import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../config/environment/app_config.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      receiveDataWhenStatusError: false,
      contentType: Headers.jsonContentType,
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          debugPrint(
            'API ${response.requestOptions.method} ${response.statusCode}',
          );
          handler.next(response);
        },
      ),
    );
  }
  return dio;
}
