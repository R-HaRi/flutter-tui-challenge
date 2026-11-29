import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/themes/style_guide.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/screens/full_route_map_screen.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/flight_leg_card.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_map.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/widgets/route_summary_details.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/shared_widgets/tp_card.dart';

class RouteSummaryCard extends StatelessWidget {
  const RouteSummaryCard({
    super.key,
    required this.route,
    this.showMapTiles = true,
  });

  final RouteResult route;
  final bool showMapTiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RouteOverview(route: route),
        const SizedBox(height: StyleGuide.sectionSpacing),
        _FlightItinerary(route: route),
        const SizedBox(height: StyleGuide.sectionSpacing),
        _RouteMapPreview(route: route, showMapTiles: showMapTiles),
      ],
    );
  }
}

class _RouteOverview extends StatelessWidget {
  const _RouteOverview({required this.route});

  final RouteResult route;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return TpCard(
      color: colors.tertiaryContainer,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: colors.onTertiaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.routeFound,
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.onTertiaryContainer,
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
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: RouteHeading(route: route),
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
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return TpCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.itinerary, style: textTheme.titleMedium),
          if (route.legs.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(l10n.noLegs),
            )
          else
            for (var index = 0; index < route.legs.length; index++)
              FlightLegCard(
                index: index + 1,
                connection: route.legs[index],
                isLast: index == route.legs.length - 1,
              ),
          const SizedBox(height: 8),
          TotalPriceTile(price: route.totalPrice),
        ],
      ),
    );
  }
}

class _RouteMapPreview extends StatelessWidget {
  const _RouteMapPreview({required this.route, required this.showMapTiles});

  final RouteResult route;
  final bool showMapTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                    l10n.routeOnMap,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.expandMap,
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
                child: RouteMap(route: route, showTiles: showMapTiles),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openFullMap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            FullRouteMapScreen(route: route, showMapTiles: showMapTiles),
      ),
    );
  }
}
