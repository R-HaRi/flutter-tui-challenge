import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:tui_trip_planner/core/error/exception_mapper.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/data/sources/trip_data_source.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';

/// Translates technical source errors at the repository boundary.
class TripRepositoryImpl implements TripRepository {
  const TripRepositoryImpl({required this.source});

  final TripDataSource source;

  @override
  Future<DataState<List<FlightConnection>>> getConnections() =>
      _load('getConnections', source.getConnections);

  @override
  Future<DataState<List<City>>> getCities() =>
      _load('getCities', source.getCities);

  Future<DataState<T>> _load<T>(
    String operation,
    Future<T> Function() fetch,
  ) async {
    try {
      return DataSuccess<T>(await fetch());
    } on Exception catch (error, stackTrace) {
      final failure = ExceptionMapper.toFailure(error);
      if (kDebugMode) {
        developer.log(
          '$operation failed: ${failure.runtimeType}',
          name: 'TripRepository',
          stackTrace: stackTrace,
        );
      }
      return DataFailed<T>(failure);
    }
  }
}
