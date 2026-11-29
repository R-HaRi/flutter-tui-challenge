import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/constants/app_assets.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/route_result.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/route_price.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';

class RouteHeading extends StatelessWidget {
  const RouteHeading({super.key, required this.route});

  final RouteResult route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final price = formatRoutePrice(context, route.totalPrice);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.routePair(route.departure, route.destination),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 3),
              Text(
                l10n.routeDetails(
                  l10n.legCount(route.legs.length),
                  l10n.stopCount(route.stopCount),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            price,
            textAlign: TextAlign.end,
            semanticsLabel: l10n.totalPriceSemantic(price),
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onTertiaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}

class TotalPriceTile extends StatelessWidget {
  const TotalPriceTile({super.key, required this.price});

  final int price;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.coins,
            width: 24,
            height: 24,
            excludeFromSemantics: true,
            colorFilter: ColorFilter.mode(
              colors.onTertiaryContainer,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.totalPrice,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onTertiaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              formatRoutePrice(context, price),
              textAlign: TextAlign.end,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
