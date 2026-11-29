import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tui_trip_planner/core/api/dio_configuration.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/data/api/api_client.dart';
import 'package:tui_trip_planner/features/trip_planner/data/repositories/trip_repository_impl.dart';
import 'package:tui_trip_planner/features/trip_planner/data/sources/remote/trip_source_remote.dart';
import 'package:tui_trip_planner/features/trip_planner/data/sources/trip_data_source.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.body, this.statusCode);

  final String body;
  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  TripDataSource sourceWithBody(String body, {int statusCode = 200}) {
    final dio = createDio()..httpClientAdapter = _JsonAdapter(body, statusCode);
    addTearDown(() => dio.close(force: true));
    return TripSourceRemote(ApiClient(dio));
  }

  test('maps a successful connections response through Retrofit', () async {
    final source = sourceWithBody('''
      {"connections":[{"from":"A","to":"B","price":10,"coordinates":{
        "from":{"lat":1,"long":2},"to":{"lat":3,"long":4}
      }}]}
    ''');

    final connection = (await source.getConnections()).single;
    expect(connection.from, 'A');
    expect(connection.to, 'B');
    expect(connection.price, 10);
    expect(connection.toCoordinate.longitude, 4);
  });

  test('filters missing city names and keeps cities without images', () async {
    final source = sourceWithBody('''
      {"cities":[{"name":" "},{"name":null,"imageUrl":null},{"imageUrl":"/unnamed.svg"},
        {"name":" A ","imageUrl":" /assets/cities/a.svg "},
        {"name":"B","imageUrl":null},{"name":"C"}]}
    ''');

    final cities = await source.getCities();
    expect(cities.map((city) => city.name), ['A', 'B', 'C']);
    expect(cities.map((city) => city.imageUrl), [
      '/assets/cities/a.svg',
      '',
      '',
    ]);
  });

  for (final (description, body) in [
    ('invalid list', '{"cities":{}}'),
    ('non-object record', '{"cities":[{"name":"A"},false]}'),
    ('invalid field type', '{"cities":[{"name":"A","imageUrl":42}]}'),
  ]) {
    test(
      'maps malformed city metadata ($description) to DataFailure',
      () async {
        final repository = TripRepositoryImpl(source: sourceWithBody(body));
        expect(
          await repository.getCities(),
          isA<DataFailed<List<City>>>().having(
            (result) => result.failure,
            'failure',
            isA<DataFailure>(),
          ),
        );
      },
    );
  }

  test('returns valid empty connection and city lists', () async {
    expect(
      await sourceWithBody('{"connections":[]}').getConnections(),
      isEmpty,
    );
    expect(await sourceWithBody('{"cities":[]}').getCities(), isEmpty);
  });

  test('rejects a non-object response explicitly at the source', () async {
    await expectLater(
      sourceWithBody('[]').getConnections(),
      throwsFormatException,
    );
  });

  test('requires a response list for both endpoints', () async {
    await expectLater(
      sourceWithBody('{}').getConnections(),
      throwsFormatException,
    );
    await expectLater(sourceWithBody('{}').getCities(), throwsFormatException);
  });

  for (final (description, body) in [
    ('empty response body', ''),
    ('malformed JSON', '{"connections":['),
    ('invalid top-level structure', '[]'),
    ('null body', 'null'),
    ('invalid list structure', '{"connections":{}}'),
    ('invalid DTO field type', '{"connections":[{"to":42}]}'),
    (
      'out-of-range connection coordinates',
      '{"connections":[{"from":"A","to":"B","price":0,"coordinates":'
          '{"from":{"lat":91,"long":0},"to":{"lat":1,"long":1}}}]}',
    ),
    ('non-object connection', '{"connections":[null]}'),
    (
      'negative price in a decoded DTO',
      '{"connections":[{"from":"A","to":"B","price":-0.5,"coordinates":'
          '{"from":{"lat":0,"long":0},"to":{"lat":1,"long":1}}}]}',
    ),
  ]) {
    test('$description reaches the boundary as a DataFailure', () async {
      final repository = TripRepositoryImpl(source: sourceWithBody(body));

      expect(
        await repository.getConnections(),
        isA<DataFailed<List<FlightConnection>>>().having(
          (result) => result.failure,
          'failure',
          isA<DataFailure>(),
        ),
      );
    });
  }

  test(
    'classifies a failed HTTP status even with a malformed error body',
    () async {
      final repository = TripRepositoryImpl(
        source: sourceWithBody('{', statusCode: 500),
      );
      expect(
        await repository.getConnections(),
        isA<DataFailed<List<FlightConnection>>>().having(
          (result) => result.failure,
          'failure',
          isA<ServerFailure>().having(
            (failure) => failure.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    },
  );

  test('lets a Dio-wrapped programming TypeError propagate', () async {
    final dio = createDio()..httpClientAdapter = _JsonAdapter('{}', 200);
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          final Object incorrect = response.data;
          handler.next(incorrect as Response<dynamic>);
        },
      ),
    );
    final repository = TripRepositoryImpl(
      source: TripSourceRemote(ApiClient(dio)),
    );

    await expectLater(repository.getConnections(), throwsA(isA<TypeError>()));
  });
}
