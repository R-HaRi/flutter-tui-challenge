import '../repositories/trip_repository.dart';
import '../entities/flight_connection.dart';
import '../../../../core/result/data_state.dart';

class GetConnectionsUseCase {
  const GetConnectionsUseCase(this._repository);

  final TripRepository _repository;

  Future<DataState<List<FlightConnection>>> call() =>
      _repository.getConnections();
}
