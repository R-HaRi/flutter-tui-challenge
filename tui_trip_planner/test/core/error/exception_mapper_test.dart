import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/core/error/exception_mapper.dart';
import 'package:tui_trip_planner/core/error/failure.dart';

void main() {
  final request = RequestOptions(path: '/connections');

  test('classifies connection, send, and transform timeouts consistently', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.transformTimeout,
    ]) {
      expect(
        ExceptionMapper.toFailure(
          DioException(requestOptions: request, type: type),
        ),
        isA<TimeoutFailure>(),
        reason: type.name,
      );
    }
  });

  test('classifies a bad certificate as a network failure', () {
    final error = DioException(
      requestOptions: request,
      type: DioExceptionType.badCertificate,
    );

    expect(ExceptionMapper.toFailure(error), isA<NetworkFailure>());
  });

  test('distinguishes cancellation from other connection failures', () {
    final error = DioException(
      requestOptions: request,
      type: DioExceptionType.cancel,
    );

    expect(ExceptionMapper.toFailure(error), isA<CancelledFailure>());
  });

  final clientErrors = <int, Matcher>{
    401: isA<UnauthorizedFailure>().having(
      (f) => f.statusCode,
      'statusCode',
      401,
    ),
    403: isA<UnauthorizedFailure>().having(
      (f) => f.statusCode,
      'statusCode',
      403,
    ),
    404: isA<ResponseFailure>().having((f) => f.statusCode, 'statusCode', 404),
  };

  for (final entry in clientErrors.entries) {
    test('classifies HTTP ${entry.key} and preserves its status', () {
      final error = DioException.badResponse(
        statusCode: entry.key,
        requestOptions: request,
        response: Response(requestOptions: request, statusCode: entry.key),
      );

      expect(ExceptionMapper.toFailure(error), entry.value);
    });
  }

  test('classifies an unrecognized Dio-wrapped exception as unknown', () {
    final error = DioException(
      requestOptions: request,
      error: Exception('unexpected'),
    );

    expect(ExceptionMapper.toFailure(error), isA<UnknownFailure>());
  });
}
