import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_trip_planner/app/app.dart';
import 'package:tui_trip_planner/config/constants/app_assets.dart';
import 'package:tui_trip_planner/core/error/failure.dart';
import 'package:tui_trip_planner/core/result/data_state.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/algorithms/cheapest_route_algorithm.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/repositories/trip_repository.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cheapest_route_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_cities_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/usecases/get_connections_usecase.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/screens/full_route_map_screen.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/destination_carousel.dart';
import 'package:tui_trip_planner/shared_widgets/tp_button.dart';
import 'package:tui_trip_planner/shared_widgets/tp_card.dart';

class _MockTripRepository extends Mock implements TripRepository {}

void main() {
  late _MockTripRepository repository;
  late TripPlannerCubit cubit;
  late List<FlightConnection> fixtureConnections;
  Failure? connectionFailure;

  const alphaCoordinate = CityCoordinate(latitude: 51.5, longitude: -0.1);
  const betaCoordinate = CityCoordinate(latitude: 35.6, longitude: 139.7);
  const gammaCoordinate = CityCoordinate(latitude: -33.9, longitude: 151.2);
  const sampleConnections = <FlightConnection>[
    FlightConnection(
      from: 'Alpha',
      to: 'Beta',
      price: 120,
      fromCoordinate: alphaCoordinate,
      toCoordinate: betaCoordinate,
    ),
    FlightConnection(
      from: 'Beta',
      to: 'Gamma',
      price: 90,
      fromCoordinate: betaCoordinate,
      toCoordinate: gammaCoordinate,
    ),
    FlightConnection(
      from: 'Alpha',
      to: 'Gamma',
      price: 500,
      fromCoordinate: alphaCoordinate,
      toCoordinate: gammaCoordinate,
    ),
  ];

  setUp(() {
    repository = _MockTripRepository();
    fixtureConnections = [];
    connectionFailure = null;
    when(() => repository.getConnections()).thenAnswer((_) async {
      final failure = connectionFailure;
      if (failure != null) return DataFailed<List<FlightConnection>>(failure);
      return DataSuccess<List<FlightConnection>>(fixtureConnections);
    });
    when(repository.getCities)
        .thenAnswer((_) async => const DataSuccess<List<City>>([]));
  });

  TripPlannerCubit createPlanner() => cubit = TripPlannerCubit(
    getConnectionsUseCase: GetConnectionsUseCase(repository),
    getCitiesUseCase: GetCitiesUseCase(repository),
    search: (useCase, from, to, connections) async =>
        useCase(departure: from, destination: to, connections: connections),
    getCheapestRouteUseCase: const GetCheapestRouteUseCase(
      CheapestRouteAlgorithm(),
    ),
  );

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(App(createPlanner: createPlanner));
    await tester.pumpAndSettle();
  }

  void setViewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Finder dropdown(String label) =>
      find.widgetWithText(DropdownButtonFormField<String>, label);

  Future<void> chooseCity(
    WidgetTester tester,
    String label,
    String city,
  ) async {
    await tester.ensureVisible(dropdown(label));
    await tester.tap(dropdown(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(city).hitTestable().last);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'carousel reveals selections and keeps manual scroll on departure changes',
    (tester) async {
      setViewport(tester, const Size(320, 1000));
      fixtureConnections = [
        for (final city in ['Beta', 'Gamma', 'Oslo', 'Paris', 'Rome'])
          FlightConnection(
            from: 'Alpha',
            to: city,
            price: 10,
            fromCoordinate: alphaCoordinate,
            toCoordinate: betaCoordinate,
          ),
      ];
      when(repository.getCities).thenAnswer(
        (_) async => const DataSuccess([
          City(name: 'Beta', imageUrl: 'http://[invalid'),
        ]),
      );
      await pumpApp(tester);

      final logo = tester.widget<Image>(
        find.ancestor(
          of: find.bySemanticsLabel('TUI logo'),
          matching: find.byType(Image),
        ),
      );
      expect(logo.image, const AssetImage(AppAssets.tuiLogo));

      final carousel = find.descendant(
        of: find.byType(DestinationCarousel),
        matching: find.byType(ListView),
      );
      final controller = tester.widget<ListView>(carousel).controller!;
      final beta = find.bySemanticsLabel('Destination Beta');
      expect(
        find.descendant(
          of: beta,
          matching: find.byIcon(Icons.location_city_rounded),
        ),
        findsOneWidget,
      );

      await tester.tap(beta);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Destination Beta, selected'),
        findsOneWidget,
      );
      final selectedOffset = controller.offset;
      expect(selectedOffset, greaterThan(0));

      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      final endOffset = controller.position.maxScrollExtent;
      expect(endOffset, greaterThan(selectedOffset));
      expect(controller.offset, closeTo(endOffset, 1));

      cubit.selectDeparture('Alpha');
      await tester.pumpAndSettle();
      expect(controller.offset, closeTo(endOffset, 1));

      final refresh = cubit.loadData();
      await tester.pump();
      await refresh;
      await tester.pumpAndSettle();
      expect(tester.widget<ListView>(carousel).controller, same(controller));
      expect(controller.offset, closeTo(endOffset, 1));
    },
  );

  testWidgets(
    'selects cities, enables a valid search, and swaps displayed values',
    (tester) async {
      setViewport(tester, const Size(800, 1200));
      fixtureConnections = sampleConnections;
      await pumpApp(tester);

      final search = find.widgetWithText(TpButton, 'Find Cheapest Route');
      expect(tester.widget<TpButton>(search).onPressed, isNull);

      await chooseCity(tester, 'From', 'Alpha');
      await chooseCity(tester, 'To', 'Alpha');
      expect(tester.widget<TpButton>(search).onPressed, isNull);

      await chooseCity(tester, 'To', 'Gamma');
      expect(tester.widget<TpButton>(search).onPressed, isNotNull);

      await tester.tap(find.byTooltip('Swap departure and destination'));
      await tester.pumpAndSettle();

      expect(
        tester.state<FormFieldState<String>>(dropdown('From')).value,
        'Gamma',
      );
      expect(
        tester.state<FormFieldState<String>>(dropdown('To')).value,
        'Alpha',
      );
    },
  );

  testWidgets('shows route summary and ordered connecting itinerary', (
    tester,
  ) async {
    setViewport(tester, const Size(800, 1800));
    fixtureConnections = sampleConnections;
    await pumpApp(tester);

    await chooseCity(tester, 'From', 'Alpha');
    await chooseCity(tester, 'To', 'Gamma');

    final search = find.text('Find Cheapest Route');
    await tester.ensureVisible(search);
    await tester.tap(search);
    await tester.pumpAndSettle();

    expect(find.text('Cheapest Route Found'), findsOneWidget);
    expect(find.text('210'), findsWidgets);
    final firstLeg = find.text('Alpha → Beta');
    final secondLeg = find.text('Beta → Gamma');
    expect(firstLeg, findsOneWidget);
    expect(secondLeg, findsOneWidget);
    expect(
      tester.getTopLeft(firstLeg).dy,
      lessThan(tester.getTopLeft(secondLeg).dy),
    );

    final fullCredit = find.text('© OpenStreetMap contributors');
    final showCredit = find.byTooltip('Show map attribution');
    final hideCredit = find.byTooltip('Hide map attribution');
    await tester.ensureVisible(showCredit);
    expect(showCredit.hitTestable(), findsOneWidget);
    expect(fullCredit, findsNothing);
    await tester.tap(showCredit);
    await tester.pumpAndSettle();
    expect(fullCredit.hitTestable(), findsOneWidget);
    await tester.tap(hideCredit);
    await tester.pumpAndSettle();
    expect(showCredit.hitTestable(), findsOneWidget);
    expect(fullCredit, findsNothing);
    final expandMap = find.byTooltip('Expand route map');
    await tester.ensureVisible(expandMap);
    await tester.tap(expandMap);
    tester.view.physicalSize = const Size(390, 760);
    await tester.pumpAndSettle();
    expect(find.byType(FullRouteMapScreen), findsOneWidget);
    expect(find.text('Route Map'), findsOneWidget);
    expect(showCredit.hitTestable(), findsOneWidget);
    expect(fullCredit, findsNothing);
    await tester.tap(showCredit.hitTestable());
    await tester.pumpAndSettle();
    expect(fullCredit.hitTestable(), findsOneWidget);
    expect(find.textContaining('1 stop'), findsOneWidget);
    final fullscreenMap = tester.widget<FlutterMap>(
      find.descendant(
        of: find.byType(FullRouteMapScreen),
        matching: find.byType(FlutterMap),
      ),
    );
    final mapController = fullscreenMap.mapController!;
    final itinerary = find.ancestor(
      of: find.text('Total Price'),
      matching: find.byType(TpCard),
    );
    expect(
      tester.getTopLeft(fullCredit.hitTestable()).dy,
      greaterThan(tester.getBottomLeft(itinerary).dy),
    );
    await tester.tap(hideCredit.hitTestable());
    await tester.pumpAndSettle();
    expect(showCredit.hitTestable(), findsOneWidget);
    expect(fullCredit, findsNothing);
    final itineraryTop = tester.getTopLeft(itinerary).dy;
    final headerBottom = tester.getBottomLeft(find.text('Route Map')).dy;
    final controlsLeft = tester.getTopLeft(find.byTooltip('Zoom in')).dx;
    final fullScreenMarkers = fullscreenMap.children
        .whereType<MarkerLayer>()
        .single
        .markers;
    for (final marker in fullScreenMarkers) {
      final markerRect = tester.getRect(find.byWidget(marker.child));
      expect(markerRect.top, greaterThan(headerBottom));
      expect(markerRect.bottom, lessThan(itineraryTop));
      expect(markerRect.right, lessThan(controlsLeft));
    }
    final previousZoom = mapController.camera.zoom;
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pumpAndSettle();
    expect(mapController.camera.zoom, lessThan(previousZoom));
    final zoomedOut = mapController.camera.zoom;
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    expect(mapController.camera.zoom, greaterThan(zoomedOut));
    await tester.tap(find.byTooltip('Back to trip planner'));
    await tester.pumpAndSettle();
    expect(find.text('Cheapest Route Found'), findsOneWidget);
  });

  testWidgets(
    'returns to planning with both selections after no route is found',
    (tester) async {
      setViewport(tester, const Size(800, 1200));
      fixtureConnections = [sampleConnections.first];
      await pumpApp(tester);

      await chooseCity(tester, 'From', 'Beta');
      await chooseCity(tester, 'To', 'Alpha');
      final search = find.text('Find Cheapest Route');
      await tester.ensureVisible(search);
      await tester.tap(search);
      await tester.pumpAndSettle();

      expect(find.text('No route found'), findsOneWidget);
      await tester.tap(find.text('Try Another Route'));
      await tester.pumpAndSettle();

      expect(
        tester.state<FormFieldState<String>>(dropdown('From')).value,
        'Beta',
      );
      expect(
        tester.state<FormFieldState<String>>(dropdown('To')).value,
        'Alpha',
      );
    },
  );

  testWidgets('shows a friendly failure and recovers when the user retries', (
    tester,
  ) async {
    setViewport(tester, const Size(800, 1200));
    connectionFailure = const DataFailure();
    await pumpApp(tester);

    expect(
      find.text('The flight information is invalid. Please try again.'),
      findsOneWidget,
    );

    connectionFailure = null;
    fixtureConnections = sampleConnections;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Plan your next trip'), findsOneWidget);
    expect(dropdown('From'), findsOneWidget);
  });

  testWidgets('pull-to-refresh loads destinations after an empty response', (
    tester,
  ) async {
    setViewport(tester, const Size(800, 900));
    await pumpApp(tester);
    expect(find.text('No cities available'), findsOneWidget);

    fixtureConnections = sampleConnections;
    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();

    expect(find.text('Explore Destinations'), findsOneWidget);
  });
  for (final brightness in Brightness.values) {
    testWidgets(
      'German ${brightness.name} planner and results fit a narrow screen at 2x text',
      (tester) async {
        setViewport(tester, const Size(320, 1150));
        final platform = tester.binding.platformDispatcher;
        platform.localesTestValue = const [Locale('de')];
        platform.textScaleFactorTestValue = 2;
        platform.platformBrightnessTestValue = brightness;
        addTearDown(platform.clearLocalesTestValue);
        addTearDown(platform.clearTextScaleFactorTestValue);
        addTearDown(platform.clearPlatformBrightnessTestValue);

        const first = 'Very Long Airport Terminal Name';
        const second = 'Another Long Destination City Name';
        fixtureConnections = [
          const FlightConnection(
            from: first,
            to: second,
            price: 1050,
            fromCoordinate: alphaCoordinate,
            toCoordinate: betaCoordinate,
          ),
        ];
        await pumpApp(tester);
        expect(find.text('Reiseziele entdecken'), findsOneWidget);
        expect(
          Theme.of(tester.element(find.byType(DestinationCarousel))).brightness,
          brightness,
        );
        cubit.selectDeparture(first);
        cubit.selectDestination(second);
        await cubit.findCheapestRoute();
        await tester.pumpAndSettle();
        final mapButton = find.byTooltip('Routenkarte vergrößern');
        await tester.ensureVisible(mapButton);
        await tester.pumpAndSettle();
        expect(find.text('1.050'), findsWidgets);
        expect(find.textContaining('Direkt'), findsOneWidget);
        await tester.tap(mapButton);
        await tester.pumpAndSettle();
        expect(find.text('Routenkarte'), findsOneWidget);
        await tester.tap(
          find.byTooltip('Kartenquellen anzeigen').hitTestable(),
        );
        await tester.pumpAndSettle();
        final credit = find.text('© OpenStreetMap contributors').hitTestable();
        final itinerary = find.ancestor(
          of: find.text('Gesamtpreis'),
          matching: find.byType(TpCard),
        );
        expect(credit, findsOneWidget);
        expect(
          tester.getTopLeft(credit).dy,
          greaterThan(tester.getBottomLeft(itinerary).dy),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'authorization failures show support guidance without a retry button',
    (tester) async {
      connectionFailure = const UnauthorizedFailure(403);
      await pumpApp(tester);
      expect(find.textContaining('Contact support'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      verify(repository.getConnections).called(1);
    },
  );
}
