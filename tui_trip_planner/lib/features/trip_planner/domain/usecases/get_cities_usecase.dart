import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';

class GetCitiesUseCase {
  const GetCitiesUseCase(this._repository);

  final TripRepository _repository;

  Future<DataState<List<City>>> call() => _repository.getCities();
}
