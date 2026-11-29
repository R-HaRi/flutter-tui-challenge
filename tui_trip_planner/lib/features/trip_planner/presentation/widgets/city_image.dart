import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/environment/app_config.dart';

enum CityImageFormat { svg, raster, unsupported }

Uri? resolveCityImageUrl(String path, {String baseUrl = AppConfig.apiBaseUrl}) {
  if (path.trim().isEmpty) return null;
  try {
    final base = Uri.parse(baseUrl);
    final uri = base.resolve(path.trim());
    return (uri.scheme == 'http' || uri.scheme == 'https') &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty
        ? uri
        : null;
  } on FormatException {
    return null;
  }
}

CityImageFormat cityImageFormat(Uri url) {
  final name = url.pathSegments.lastOrNull?.toLowerCase() ?? '';
  if (name.endsWith('.svg')) return CityImageFormat.svg;
  if (name.endsWith('.png') ||
      name.endsWith('.jpg') ||
      name.endsWith('.jpeg') ||
      !name.contains('.')) {
    return CityImageFormat.raster;
  }
  return CityImageFormat.unsupported;
}

class CityImage extends StatelessWidget {
  const CityImage({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: Icon(
          Icons.location_city_rounded,
          size: 42,
          color: colors.primary,
        ),
      ),
    );
    final url = resolveCityImageUrl(path);
    if (url == null) return placeholder;
    return switch (cityImageFormat(url)) {
      CityImageFormat.svg => SvgPicture.network(
        url.toString(),
        fit: BoxFit.cover,
        placeholderBuilder: (_) => placeholder,
        errorBuilder: (_, _, _) => placeholder,
      ),
      CityImageFormat.raster => Image.network(
        url.toString(),
        fit: BoxFit.cover,
        frameBuilder: (_, child, frame, synchronous) =>
            synchronous || frame != null ? child : placeholder,
        errorBuilder: (_, _, _) => placeholder,
      ),
      CityImageFormat.unsupported => placeholder,
    };
  }
}
