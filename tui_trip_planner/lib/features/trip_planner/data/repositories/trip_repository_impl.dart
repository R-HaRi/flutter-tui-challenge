import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/repository/i_repository_impl.dart';
import '../../../../core/result/data_state.dart';
import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/repositories/trip_repository.dart';
import '../sources/trip_data_source.dart';

/// Translates technical source errors at the repository boundary.
class TripRepositoryImpl
    implements TripRepository, IRepositoryImpl<TripDataSource> {
  const TripRepositoryImpl({required this.source, this.cache});

  @override
  final TripDataSource source;

  @override
  final TripDataSource? cache;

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
