import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../config/environment/app_config.dart';
import '../core/api/client/api_client.dart';
import '../core/api/dio_configuration.dart';
import '../features/trip_planner/data/repositories/trip_repository_impl.dart';
import '../features/trip_planner/data/sources/trip_data_source.dart';
import '../features/trip_planner/data/sources/remote/trip_source_remote.dart';
import '../features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import '../features/trip_planner/domain/repositories/trip_repository.dart';
import '../features/trip_planner/domain/usecases/get_connections_usecase.dart';
import '../features/trip_planner/domain/usecases/get_cities_usecase.dart';
import '../features/trip_planner/domain/usecases/get_cheapest_route_usecase.dart';
import '../features/trip_planner/presentation/cubit/trip_planner_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<ApiClient>()) return;

  sl.registerLazySingleton<Dio>(createDio);
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(sl<Dio>(), baseUrl: AppConfig.apiBaseUrl),
  );
  sl.registerLazySingleton<TripDataSource>(
    () => TripSourceRemote(sl<ApiClient>()),
  );
  sl.registerLazySingleton<TripRepository>(
    () => TripRepositoryImpl(source: sl<TripDataSource>(),),
  );
  sl.registerLazySingleton<CheapestRouteAlgorithm>(CheapestRouteAlgorithm.new);
  sl.registerLazySingleton<GetConnectionsUseCase>(
    () => GetConnectionsUseCase(sl<TripRepository>()),
  );
  sl.registerLazySingleton<GetCitiesUseCase>(
    () => GetCitiesUseCase(sl<TripRepository>()),
  );
  sl.registerLazySingleton<GetCheapestRouteUseCase>(
    () => GetCheapestRouteUseCase(sl<CheapestRouteAlgorithm>()),
  );
  sl.registerFactory<TripPlannerCubit>(
    () => TripPlannerCubit(
      getConnectionsUseCase: sl<GetConnectionsUseCase>(),
      getCitiesUseCase: sl<GetCitiesUseCase>(),
      getCheapestRouteUseCase: sl<GetCheapestRouteUseCase>(),
    ),
  );
}
