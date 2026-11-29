import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/constants/app_assets.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_state.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/shared_widgets/tp_button.dart';
import 'package:tui_trip_planner/shared_widgets/tp_dropdown.dart';

class CitySelectionSection extends StatelessWidget {
  const CitySelectionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TripPlannerCubit>();
    final l10n = AppLocalizations.of(context);
    final (cities, departure, destination, canSelect, canSwap) = context.select(
      (TripPlannerCubit cubit) {
        final state = cubit.state;
        final data = state.dataOrDefault;
        return (
          data.availableCities,
          data.departure,
          data.destination,
          state.canSelect,
          state.canSwap,
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  TpDropdown<String>(
                    label: l10n.fromCity,
                    value: departure,
                    items: _cityItems('From', cities),
                    prefixIcon: Icons.flight_rounded,
                    onChanged: !canSelect
                        ? null
                        : (city) {
                            if (city != null) cubit.selectDeparture(city);
                          },
                  ),
                  const SizedBox(height: 8),
                  TpDropdown<String>(
                    label: l10n.toCity,
                    value: destination,
                    items: _cityItems('To', cities),
                    prefixIcon: Icons.location_on_outlined,
                    onChanged: !canSelect
                        ? null
                        : (city) {
                            if (city != null) cubit.selectDestination(city);
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: l10n.swap,
              onPressed: canSwap ? cubit.swapCities : null,
              icon: SvgPicture.asset(
                AppAssets.swap,
                width: 23,
                height: 23,
                excludeFromSemantics: true,
              ),
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(context).colorScheme.surface,
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _SearchButton(),
      ],
    );
  }

  List<DropdownMenuItem<String>> _cityItems(String label, List<String> cities) {
    return [
      for (final city in cities)
        DropdownMenuItem(
          key: ValueKey('$label-option-$city'),
          value: city,
          child: Tooltip(
            message: city,
            excludeFromSemantics: true,
            child: Text(city, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ),
    ];
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton();

  @override
  Widget build(BuildContext context) {
    final (canSearch, searching) = context.select(
      (TripPlannerCubit cubit) =>
          (cubit.state.canSearch, cubit.state is TripPlannerRouteSearching),
    );
    final l10n = AppLocalizations.of(context);
    return TpButton(
      label: searching ? l10n.finding : l10n.findRoute,
      onPressed: canSearch
          ? context.read<TripPlannerCubit>().findCheapestRoute
          : null,
      icon: const Icon(Icons.search_rounded, size: 23),
      isLoading: searching,
      loadingSemanticsLabel: l10n.searching,
      fullWidth: true,
    );
  }
}
