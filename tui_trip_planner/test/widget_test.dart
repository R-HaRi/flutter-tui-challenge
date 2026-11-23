import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_trip_planner/app/app.dart';
import 'package:tui_trip_planner/app/dependency_injection.dart';
import 'package:tui_trip_planner/config/constants/app_assets.dart';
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
import 'package:tui_trip_planner/features/trip_planner/presentation/screens/full_route_map_screen.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/destination_carousel.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_map.dart';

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

  setUp(() async {
    await sl.reset();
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
    sl.registerFactory<TripPlannerCubit>(
      () => cubit = TripPlannerCubit(
        getConnectionsUseCase: GetConnectionsUseCase(repository),
        getCitiesUseCase: GetCitiesUseCase(repository),
        getCheapestRouteUseCase: const GetCheapestRouteUseCase(
          CheapestRouteAlgorithm(),
        ),
      ),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const App());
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

    final expandMap = find.byTooltip('Expand route map');
    await tester.ensureVisible(expandMap);
    await tester.tap(expandMap);
    tester.view.physicalSize = const Size(390, 760);
    await tester.pumpAndSettle();
    expect(find.byType(FullRouteMapScreen), findsOneWidget);
    expect(find.text('Route Map'), findsOneWidget);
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

  testWidgets('map unwraps antimeridian legs and omits invalid coordinates', (
    tester,
  ) async {
    setViewport(tester, const Size(320, 600));
    const first = CityCoordinate(latitude: 10, longitude: 170);
    const second = CityCoordinate(latitude: 12, longitude: -170);
    const invalid = CityCoordinate(latitude: 91, longitude: 0);
    const validLeg = FlightConnection(
      from: 'Western Airport Terminal',
      to: 'Eastern Airport Terminal',
      price: 10,
      fromCoordinate: first,
      toCoordinate: second,
    );
    const invalidLeg = FlightConnection(
      from: 'Eastern Airport Terminal',
      to: 'Invalid',
      price: 10,
      fromCoordinate: second,
      toCoordinate: invalid,
    );

    Future<void> showRoute(List<FlightConnection> legs) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: double.infinity,
            height: 190,
            child: RouteMap(
              route: RouteResult(
                departure: validLeg.from,
                destination: validLeg.to,
                legs: legs,
                totalPrice: 10,
              ),
            ),
          ),
        ),
      ),
    );

    await showRoute([validLeg, invalidLeg]);
    await tester.pump();

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    final layers = map.children.whereType<PolylineLayer>().single;
    final polyline = layers.polylines.single;
    expect(polyline.points.map((point) => point.longitude), [170, 190]);
    final markers = map.children.whereType<MarkerLayer>().single.markers;
    expect(markers.map((marker) => marker.point.longitude), [170, 190, 180]);
    final viewport = tester.getRect(find.byType(FlutterMap));
    for (final marker in markers) {
      final markerRect = tester.getRect(find.byWidget(marker.child));
      expect(
        viewport.intersect(markerRect),
        markerRect,
        reason: 'Marker at ${marker.point} should fit within $viewport.',
      );
    }

    await showRoute([invalidLeg]);
    expect(find.byType(FlutterMap), findsNothing);
    expect(find.text('Route coordinates are unavailable.'), findsOneWidget);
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
}
