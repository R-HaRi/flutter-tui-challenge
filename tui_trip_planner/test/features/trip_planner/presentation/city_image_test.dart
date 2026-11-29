import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/city_image.dart';

void main() {
  test('resolves relative, absolute, and signed image URLs safely', () {
    const baseUrl = 'https://example.org/api/';
    expect(
      resolveCityImageUrl('/assets/a.svg?v=2', baseUrl: baseUrl).toString(),
      'https://example.org/assets/a.svg?v=2',
    );
    expect(
      resolveCityImageUrl(
        'https://images.example.org/a.png',
        baseUrl: baseUrl,
      ).toString(),
      'https://images.example.org/a.png',
    );
    for (final path in [
      '',
      'http://[invalid',
      'file:///a.svg',
      'https://name:password@example.org/a.svg',
    ]) {
      expect(resolveCityImageUrl(path, baseUrl: baseUrl), isNull);
    }
  });

  test('uses the path extension independently of query strings', () {
    for (final (path, format) in [
      ('/a.SVG?type=.png', CityImageFormat.svg),
      ('/a.png?token=abc', CityImageFormat.raster),
      ('/a.jpg', CityImageFormat.raster),
      ('/a.jpeg', CityImageFormat.raster),
      ('/image/123', CityImageFormat.raster),
      ('/a.pdf', CityImageFormat.unsupported),
    ]) {
      expect(cityImageFormat(Uri.parse('https://example.org$path')), format);
    }
  });

  testWidgets('missing and failed images show the fallback', (tester) async {
    for (final path in [
      '',
      'https://example.org/missing.svg',
      'https://example.org/missing.jpg',
    ]) {
      await tester.pumpWidget(MaterialApp(home: CityImage(path: path)));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.location_city_rounded), findsOneWidget);
    }
  });

  test('SVG and raster loaders use reusable cache keys', () {
    const url = 'https://example.org/a.svg';
    expect(
      const SvgNetworkLoader(url).cacheKey(null),
      const SvgNetworkLoader(url).cacheKey(null),
    );
    expect(const NetworkImage(url), const NetworkImage(url));
    expect(svg.cache.maximumSize, greaterThan(0));
    expect(svg.cache.maximumByteSize, greaterThan(0));
  });
}
