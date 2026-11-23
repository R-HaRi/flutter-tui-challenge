import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/constants/app_assets.dart';
import '../../../../config/themes/style_guide.dart';
import '../../../../shared_widgets/tp_card.dart';
import '../../domain/entities/route_result.dart';
import '../screens/full_route_map_screen.dart';
import 'flight_leg_card.dart';
import 'route_map.dart';

class RouteSummaryCard extends StatelessWidget {
  const RouteSummaryCard({super.key, required this.route});

  final RouteResult route;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RouteOverview(route: route),
        const SizedBox(height: StyleGuide.sectionSpacing),
        _FlightItinerary(route: route),
        const SizedBox(height: StyleGuide.sectionSpacing),
        _RouteMapPreview(route: route),
      ],
    );
  }
}

class _RouteOverview extends StatelessWidget {
  const _RouteOverview({required this.route});

  final RouteResult route;

  @override
  Widget build(BuildContext context) {
    final stops = route.legs.isEmpty ? 0 : route.legs.length - 1;
    final textTheme = Theme.of(context).textTheme;
    return TpCard(
      color: StyleGuide.successContainerColor,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: StyleGuide.successColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Cheapest Route Found',
                  style: textTheme.titleSmall?.copyWith(
                    color: StyleGuide.successColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${route.departure} → ${route.destination}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(height: 1.15),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${route.legs.length} '
                        '${route.legs.length == 1 ? 'flight leg' : 'flight legs'} · $stops '
                        '${stops == 1 ? 'stop' : 'stops'}',
                        style: textTheme.bodySmall?.copyWith(
                          color: StyleGuide.mutedTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${route.totalPrice}',
                  semanticsLabel: 'Total price ${route.totalPrice}',
                  style: textTheme.headlineMedium?.copyWith(
                    color: StyleGuide.successColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlightItinerary extends StatelessWidget {
  const _FlightItinerary({required this.route});

  final RouteResult route;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TpCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Flight Itinerary', style: textTheme.titleMedium),
          if (route.legs.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('No flight legs are available for this route.'),
            )
          else
            for (var index = 0; index < route.legs.length; index++)
              FlightLegCard(
                index: index + 1,
                connection: route.legs[index],
                isLast: index == route.legs.length - 1,
              ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: StyleGuide.successContainerColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  AppAssets.coins,
                  width: 25,
                  height: 25,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Total Price',
                    style: textTheme.labelSmall?.copyWith(
                      color: StyleGuide.successColor,
                    ),
                  ),
                ),
                Text(
                  '${route.totalPrice}',
                  style: textTheme.titleLarge?.copyWith(
                    color: StyleGuide.successColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteMapPreview extends StatelessWidget {
  const _RouteMapPreview({required this.route});

  final RouteResult route;

  @override
  Widget build(BuildContext context) {
    return TpCard(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Route on Map',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Expand route map',
                  onPressed: () => _openFullMap(context),
                  icon: const Icon(Icons.open_in_full_rounded),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final height = (constraints.maxWidth * 0.42)
                  .clamp(190.0, 220.0)
                  .toDouble();
              return SizedBox(
                height: height,
                child: RouteMap(route: route),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openFullMap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FullRouteMapScreen(route: route)),
    );
  }
}
