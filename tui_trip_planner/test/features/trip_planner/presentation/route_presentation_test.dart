import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/themes/app_theme.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cheapest_route_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cities_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_connections_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_state.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/route_price.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_summary_details.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/trip_planner_states.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/l10n/localization_delegates.dart';

class _UnavailableRepository implements TripRepository {
  @override
  Future<DataState<List<City>>> getCities() async => const DataSuccess([]);

  @override
  Future<DataState<List<FlightConnection>>> getConnections() async =>
      const DataFailed(UnauthorizedFailure(403));
}

void main() {
  const goldenKey = Key('content-capture');

  Widget frame(Widget child, {Locale locale = const Locale('en')}) =>
      MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: goldenKey,
              child: Material(
                child: SizedBox(
                  width: 420,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [child],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('English and German plurals and locale-sensitive price formats', (
    tester,
  ) async {
    const key = Key('formatting-probe');
    for (final (locale, direct, one, many, decimal, currency, formatted) in [
      (
        const Locale('en'),
        'Direct',
        '1 stop',
        '2 stops',
        '1,050',
        'GBP',
        '£1,050.00',
      ),
      (
        const Locale('de'),
        'Direkt',
        '1 Zwischenstopp',
        '2 Zwischenstopps',
        '1.050',
        'EUR',
        '1.050,00\u00a0€',
      ),
    ]) {
      await tester.pumpWidget(frame(const SizedBox(key: key), locale: locale));
      final context = tester.element(find.byKey(key));
      final l10n = AppLocalizations.of(context);
      expect(
        [l10n.stopCount(0), l10n.stopCount(1), l10n.stopCount(2)],
        [direct, one, many],
      );
      expect(formatRoutePrice(context, 1050, currency: ''), decimal);
      expect(formatRoutePrice(context, 1050, currency: 'ZZZ'), decimal);
      expect(formatRoutePrice(context, 1050, currency: currency), formatted);
      expect(formatRoutePrice(context, 1050, currency: 'CHF'), contains('CHF'));
      expect(formatRoutePrice(context, 1050, currency: 'XXX'), decimal);
    }
  });

  testWidgets('route summary golden', (tester) async {
    final route = RouteResult(
      departure: 'London',
      destination: 'Tokyo',
      totalPrice: 1050,
      legs: const [
        FlightConnection(
          from: 'London',
          to: 'Tokyo',
          price: 1050,
          fromCoordinate: CityCoordinate(latitude: 51, longitude: 0),
          toCoordinate: CityCoordinate(latitude: 35, longitude: 139),
        ),
      ],
    );

    await tester.pumpWidget(
      frame(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RouteHeading(route: route),
            const SizedBox(height: 12),
            TotalPriceTile(price: route.totalPrice),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/route_summary.png'),
    );
  });

  testWidgets('authorization error golden', (tester) async {
    final repository = _UnavailableRepository();
    final cubit = TripPlannerCubit(
      getConnectionsUseCase: GetConnectionsUseCase(repository),
      getCitiesUseCase: GetCitiesUseCase(repository),
      getCheapestRouteUseCase: const GetCheapestRouteUseCase(
        CheapestRouteAlgorithm(),
      ),
    );
    addTearDown(cubit.close);
    await cubit.loadData();
    await tester.pumpWidget(
      frame(
        BlocProvider.value(
          value: cubit,
          child: TripPlannerStatusSection(state: cubit.state),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(cubit.state, isA<TripPlannerFailure>());
    await expectLater(
      find.byKey(goldenKey),
      matchesGoldenFile('goldens/authorization_error.png'),
    );
  });
}
