import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/core/api/dio_configuration.dart';
import 'package:tui_trip_planner/core/error/exception_mapper.dart';
import 'package:tui_trip_planner/core/error/failure.dart';

import '../../../integration_test/fixtures/api_fixture.dart';

void main() {
  DioException timeout(RequestOptions options) => DioException.receiveTimeout(
    timeout: const Duration(seconds: 12),
    requestOptions: options,
  );

  test(
    'retries a transient timeout and retains the original options',
    () async {
      var attempts = 0;
      final dio =
          createDio(baseUrl: 'https://example.org', retryDelay: Duration.zero)
            ..httpClientAdapter = FixtureAdapter((options) async {
              expect(options.uri.toString(), 'https://example.org/cities?q=A');
              expect(options.headers['x-test'], 'value');
              if (++attempts == 1) throw timeout(options);
              return fixtureJson('{"cities":[]}');
            });
      addTearDown(dio.close);

      final response = await dio.get<Map<String, dynamic>>(
        '/cities',
        queryParameters: {'q': 'A'},
        options: Options(headers: {'x-test': 'value'}),
      );
      expect(response.data, {'cities': []});
      expect(attempts, 2);
    },
  );

  test(
    'exhausts two retries and preserves the final timeout failure',
    () async {
      var attempts = 0;
      final dio = createDio(retryDelay: Duration.zero)
        ..httpClientAdapter = FixtureAdapter((options) async {
          attempts++;
          throw timeout(options);
        });
      addTearDown(dio.close);
      await expectLater(
        dio.get('/cities'),
        throwsA(
          isA<DioException>().having(
            ExceptionMapper.toFailure,
            'mapped failure',
            isA<TimeoutFailure>(),
          ),
        ),
      );
      expect(attempts, 3);
    },
  );

  test(
    'does not retry timeouts on POST or authentication errors on GET',
    () async {
      var attempts = 0;
      final dio = createDio(retryDelay: Duration.zero)
        ..httpClientAdapter = FixtureAdapter((options) async {
          attempts++;
          if (options.method == 'POST') throw timeout(options);
          return fixtureJson('{', 401);
        });
      addTearDown(dio.close);
      await expectLater(dio.post('/cities'), throwsA(isA<DioException>()));
      await expectLater(
        dio.get('/cities'),
        throwsA(
          isA<DioException>().having(
            ExceptionMapper.toFailure,
            'mapped failure',
            isA<UnauthorizedFailure>(),
          ),
        ),
      );
      expect(attempts, 2);
    },
  );

  test('cancels a pending retry', () async {
    var attempts = 0;
    final started = Completer<void>();
    final token = CancelToken();
    final dio = createDio()
      ..httpClientAdapter = FixtureAdapter((options) async {
        attempts++;
        started.complete();
        throw timeout(options);
      });
    addTearDown(dio.close);
    final request = dio.get('/cities', cancelToken: token);
    final assertion = expectLater(
      request,
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );
    await started.future;
    token.cancel();
    await assertion;
    expect(attempts, 1);
  });
}
