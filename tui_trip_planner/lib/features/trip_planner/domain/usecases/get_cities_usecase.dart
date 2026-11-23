import '../../../../core/result/data_state.dart';
import '../entities/city.dart';
import '../repositories/trip_repository.dart';

class GetCitiesUseCase {
  const GetCitiesUseCase(this._repository);

  final TripRepository _repository;

  Future<DataState<List<City>>> call() => _repository.getCities();
}
