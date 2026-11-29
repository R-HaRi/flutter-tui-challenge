import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';

class GetConnectionsUseCase {
  const GetConnectionsUseCase(this._repository);

  final TripRepository _repository;

  Future<DataState<List<FlightConnection>>> call() =>
      _repository.getConnections();
}
