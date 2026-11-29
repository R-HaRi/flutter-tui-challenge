import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/features/trip_planner/domain/entities/flight_connection.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/route_price.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';

class FlightLegCard extends StatelessWidget {
  const FlightLegCard({
    super.key,
    required this.index,
    required this.connection,
    required this.isLast,
  });

  final int index;
  final FlightConnection connection;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Semantics(
                label: l10n.flightNumber(index),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.flight_rounded,
                    size: 19,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.routePair(connection.from, connection.to),
                  style: textTheme.labelSmall,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  formatRoutePrice(context, connection.price),
                  style: textTheme.labelSmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, indent: 44, color: colors.outlineVariant),
      ],
    );
  }
}
