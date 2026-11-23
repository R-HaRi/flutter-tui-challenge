import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/data/repositories/trip_repository_impl.dart';
import 'package:tui_trip_planner/features/trip_planner/data/sources/trip_data_source.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';

class MockTripSource extends Mock implements TripDataSource {}

void main() {
  late MockTripSource source;
  late TripRepositoryImpl repository;

  const connections = [
    FlightConnection(
      from: 'A',
      to: 'B',
      price: 10,
      fromCoordinate: CityCoordinate(latitude: 0, longitude: 0),
      toCoordinate: CityCoordinate(latitude: 1, longitude: 1),
    ),
  ];

  setUp(() {
    source = MockTripSource();
    repository = TripRepositoryImpl(source: source);
  });

  test(
    'fetches connections once and returns source data without a cache',
    () async {
      when(() => source.getConnections()).thenAnswer((_) async => connections);

      final result = await repository.getConnections();

      expect(
        (result as DataSuccess<List<FlightConnection>>).data,
        same(connections),
      );
      verify(() => source.getConnections()).called(1);
      verifyNoMoreInteractions(source);
    },
  );

  for (final (type, failure) in [
    (DioExceptionType.connectionError, isA<NetworkFailure>()),
    (DioExceptionType.receiveTimeout, isA<TimeoutFailure>()),
  ]) {
    test('maps ${type.name} and only invokes the source once', () async {
      when(() => source.getConnections()).thenAnswer((_) async {
        throw DioException(
          requestOptions: RequestOptions(path: '/connections'),
          type: type,
        );
      });

      final result = await repository.getConnections();

      expect((result as DataFailed<List<FlightConnection>>).failure, failure);
      verify(() => source.getConnections()).called(1);
      verifyNoMoreInteractions(source);
    });
  }

  test('maps source validation failures to DataFailure', () async {
    when(() => source.getCities()).thenThrow(const FormatException('bad data'));

    expect(
      await repository.getCities(),
      isA<DataFailed<List<City>>>().having(
        (result) => result.failure,
        'failure',
        isA<DataFailure>(),
      ),
    );
  });

  test('maps an unexpected Exception to UnknownFailure', () async {
    when(() => source.getConnections()).thenThrow(Exception('unexpected'));

    final result = await repository.getConnections();

    expect(
      (result as DataFailed<List<FlightConnection>>).failure,
      isA<UnknownFailure>(),
    );
  });

  test('propagates a programming error from the source', () async {
    final error = AssertionError('broken source');
    when(() => source.getConnections()).thenThrow(error);

    await expectLater(repository.getConnections(), throwsA(same(error)));
  });
}
