import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/environment/map_tile_config.dart';
import 'package:tui_trip_planner/config/themes/app_theme.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/city_coordinate.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_map.dart';
import 'package:tui_trip_planner/l10n/localization_delegates.dart';

void main() {
  const mapFrame = Key('map-frame');

  void setViewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> pumpRouteMap(
    WidgetTester tester,
    RouteResult route, {
    bool showTiles = true,
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      theme: brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: SizedBox(
          width: double.infinity,
          height: 190,
          child: RepaintBoundary(
            key: mapFrame,
            child: RouteMap(route: route, showTiles: showTiles),
          ),
        ),
      ),
    ),
  );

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

    Future<void> showRoute(List<FlightConnection> legs) => pumpRouteMap(
      tester,
      RouteResult(
        departure: validLeg.from,
        destination: validLeg.to,
        legs: legs,
        totalPrice: 10,
      ),
    );

    await showRoute([validLeg, invalidLeg]);
    await tester.pump();

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    final layers = tester.widget<RouteLineLayer>(find.byType(RouteLineLayer));
    expect(
      find.descendant(
        of: find.byType(RouteLineLayer),
        matching: find.byType(CustomPaint),
      ),
      paints..line(),
    );
    final points = layers.legs.single;
    expect(points.map((point) => point.longitude), [170, 190]);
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

    final tileLayer = map.children.whereType<TileLayer>().single;
    expect(
      tileLayer.urlTemplate,
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    );
    expect(
      tileLayer.tileProvider.headers['User-Agent'],
      contains('Trip-Planner'),
    );

    await showRoute([invalidLeg]);
    expect(find.byType(FlutterMap), findsNothing);
    expect(find.text('Route coordinates are unavailable.'), findsOneWidget);
  });

  testWidgets('shows, expands, links, and collapses map attribution', (
    tester,
  ) async {
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    setViewport(tester, const Size(320, 600));
    final route = RouteResult(
      departure: 'London',
      destination: 'Paris',
      legs: const [
        FlightConnection(
          from: 'London',
          to: 'Paris',
          price: 10,
          fromCoordinate: CityCoordinate(latitude: 51.51, longitude: -0.13),
          toCoordinate: CityCoordinate(latitude: 48.86, longitude: 2.35),
        ),
      ],
      totalPrice: 10,
    );
    final calls = <MethodCall>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final compact = find.text('© OpenStreetMap');
    final full = find.text(MapTileConfig.attribution);
    final icon = find.byIcon(Icons.info_outline);
    final show = find.byTooltip('Show map attribution');
    final hide = find.byTooltip('Hide map attribution');
    final panel = find.byType(AnimatedSize);
    final background = find.byWidgetPredicate(
      (widget) => widget is Material && widget.child is AnimatedSize,
    );

    await pumpRouteMap(tester, route);
    await tester.pumpAndSettle();
    expect(compact, findsNothing);
    expect(full, findsNothing);
    expect(icon.hitTestable(), findsOneWidget);
    expect(tester.widget<Material>(background).color?.a, closeTo(0.6, 0.01));
    final mapBounds = tester.getRect(find.byType(FlutterMap));
    final iconBounds = tester.getRect(find.byType(IconButton));
    expect(iconBounds.size, const Size(48, 48));
    expect(tester.getRect(panel), iconBounds);
    expect(iconBounds.right, greaterThan(mapBounds.right - 8));
    expect(iconBounds.bottom, greaterThan(mapBounds.bottom - 8));
    await expectLater(
      find.byKey(mapFrame),
      matchesGoldenFile('goldens/route_map_attribution_compact.png'),
    );

    await pumpRouteMap(
      tester,
      route,
      brightness: Brightness.dark,
      textScale: 2,
    );
    await tester.tap(show);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final midway = tester.getRect(panel);
    expect(midway.width, greaterThan(iconBounds.width));
    expect(midway.right, iconBounds.right);
    await tester.pumpAndSettle();
    expect(full.hitTestable(), findsOneWidget);
    expect(icon.hitTestable(), findsOneWidget);
    final expanded = tester.getRect(panel);
    expect(expanded.width, greaterThan(midway.width));
    expect(expanded.right, iconBounds.right);
    expect(calls, isEmpty);
    await expectLater(
      find.byKey(mapFrame),
      matchesGoldenFile('goldens/route_map_attribution_expanded.png'),
    );

    await tester.tap(full);
    expect(calls.single.arguments['url'], MapTileConfig.attributionUrl);
    await tester.tap(hide);
    await tester.pumpAndSettle();
    expect(icon.hitTestable(), findsOneWidget);
    expect(show.hitTestable(), findsOneWidget);
    expect(full, findsNothing);
    expect(tester.getRect(panel), iconBounds);

    await pumpRouteMap(tester, route, showTiles: false);
    expect(icon, findsNothing);
    expect(find.byType(TileLayer), findsNothing);
  });
}
