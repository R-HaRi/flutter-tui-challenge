import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import 'failure.dart';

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
    DioExceptionType.unknown => _fromUnknownDio(error),
  };

  static Failure _fromUnknownDio(DioException error) {
    final cause = error.error;
    // Retrofit asks Dio for a JSON map. A non-object body fails at this cast
    // before the generated DTO parser can report a decoding error.
    if (cause is TypeError) {
      // Chrome includes Dart runtime cast frames before the Dio call site.
      final origin = cause.stackTrace
          ?.toString()
          .split('\n')
          .firstWhere(
            (frame) => frame.trim().isNotEmpty && !frame.contains('/dart-sdk/'),
            orElse: () => '',
          );
      if (origin != null &&
          origin.contains('assureResponse') &&
          (origin.contains('DioMixin.') ||
              origin.contains('package:dio/src/dio_mixin.dart'))) {
        return const DataFailure();
      }
    }
    return _fromCause(cause, error.stackTrace);
  }

  static Failure _fromCause(Object? cause, [StackTrace? stackTrace]) {
    if (cause case CheckedFromJsonException(
      :final innerError,
      :final innerStack,
    )) {
      // A cast in generated JSON decoding indicates a malformed field.
      if (innerError is TypeError) return const DataFailure();
      cause = innerError;
      stackTrace = innerStack ?? stackTrace;
    }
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
