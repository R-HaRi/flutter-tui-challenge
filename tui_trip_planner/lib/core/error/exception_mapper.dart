import 'package:dio/dio.dart';
import 'package:tui_trip_planner/core/error/failure.dart';

abstract final class ExceptionMapper {
  static Failure toFailure(Exception error) =>
      error is DioException ? _fromDio(error) : _fromCause(error);

  static Failure _fromDio(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => const TimeoutFailure(),
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate => const NetworkFailure(),
    DioExceptionType.cancel => const CancelledFailure(),
    DioExceptionType.badResponse => switch (error.response?.statusCode) {
      final int code when code == 401 || code == 403 => UnauthorizedFailure(
        code,
      ),
      final int code when code >= 500 && code < 600 => ServerFailure(code),
      final code => ResponseFailure(code),
    },
    DioExceptionType.unknown => _fromCause(error.error, error.stackTrace),
  };

  static Failure _fromCause(Object? cause, [StackTrace? stackTrace]) {
    if (cause is Error) {
      Error.throwWithStackTrace(
        cause,
        cause.stackTrace ?? stackTrace ?? StackTrace.current,
      );
    }
    return cause is FormatException
        ? const DataFailure()
        : const UnknownFailure();
  }
}
