import 'package:dio/dio.dart';
import 'package:tui_trip_planner/config/environment/app_config.dart';

const _requestTimeout = Duration(seconds: 12);
const _retryCount = 2;
const _retryKey = 'timeoutRetryAttempt';

Dio createDio({
  String baseUrl = AppConfig.apiBaseUrl,
  Duration retryDelay = const Duration(milliseconds: 250),
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: _requestTimeout,
      receiveTimeout: _requestTimeout,
      receiveDataWhenStatusError: false,
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) async {
        final options = error.requestOptions;
        final attempt = options.extra[_retryKey] as int? ?? 0;
        final timedOut = switch (error.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout => true,
          _ => false,
        };
        if (!timedOut || options.method != 'GET' || attempt >= _retryCount) {
          handler.next(error);
          return;
        }
        final token = options.cancelToken;
        final delay = Future<void>.delayed(retryDelay * (attempt + 1));
        if (token == null) {
          await delay;
        } else {
          await Future.any([delay, token.whenCancel]);
          if (token.cancelError case final cancellation?) {
            handler.reject(cancellation);
            return;
          }
        }

        try {
          final response = await dio.fetch<dynamic>(
            options.copyWith(extra: {...options.extra, _retryKey: attempt + 1}),
          );
          handler.resolve(response);
        } on DioException catch (failure) {
          handler.reject(failure);
        }
      },
    ),
  );
  return dio;
}
