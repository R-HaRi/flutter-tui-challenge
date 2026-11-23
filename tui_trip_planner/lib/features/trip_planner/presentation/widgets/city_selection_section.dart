import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/constants/app_assets.dart';
import '../../../../config/themes/style_guide.dart';
import '../../../../shared_widgets/tp_button.dart';
import '../../../../shared_widgets/tp_dropdown.dart';
import '../cubit/trip_planner_cubit.dart';
import '../cubit/trip_planner_state.dart';

class CitySelectionSection extends StatelessWidget {
  const CitySelectionSection({super.key, required this.state});

  final TripPlannerState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TripPlannerCubit>();
    final data = state.dataOrDefault;
    final isLoading =
        state is TripPlannerLoading || state is TripPlannerRouteSearching;
    final hasValidSelections =
        data.departure != null &&
        data.destination != null &&
        data.availableCities.contains(data.departure) &&
        data.availableCities.contains(data.destination) &&
        data.departure != data.destination;
    final canSearch = hasValidSelections && !isLoading;
    final isSearching = state is TripPlannerRouteSearching;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  TpDropdown<String>(
                    key: ValueKey('From-${data.departure ?? 'none'}'),
                    label: 'From',
                    value: data.departure,
                    items: _cityItems('From', data.availableCities),
                    prefixIcon: Icons.flight_rounded,
                    onChanged: isLoading
                        ? null
                        : (city) {
                            if (city != null) cubit.selectDeparture(city);
                          },
                  ),
                  const SizedBox(height: 8),
                  TpDropdown<String>(
                    key: ValueKey('To-${data.destination ?? 'none'}'),
                    label: 'To',
                    value: data.destination,
                    items: _cityItems('To', data.availableCities),
                    prefixIcon: Icons.location_on_outlined,
                    onChanged: isLoading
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
              tooltip: 'Swap departure and destination',
              onPressed: canSearch ? cubit.swapCities : null,
              icon: SvgPicture.asset(
                AppAssets.swap,
                width: 23,
                height: 23,
                excludeFromSemantics: true,
              ),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              style: IconButton.styleFrom(
                foregroundColor: StyleGuide.primaryColor,
                backgroundColor: Colors.white,
                side: const BorderSide(color: StyleGuide.borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: StyleGuide.primaryGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TpButton(
            label: isSearching ? 'Finding Route…' : 'Find Cheapest Route',
            onPressed: canSearch ? cubit.findCheapestRoute : null,
            icon: const Icon(Icons.search_rounded, size: 23),
            isLoading: isSearching,
            loadingSemanticsLabel: 'Searching routes',
            fullWidth: true,
            maxLines: 2,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white70,
              shadowColor: Colors.transparent,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<DropdownMenuItem<String>> _cityItems(String label, List<String> cities) {
    return [
      for (final city in cities)
        DropdownMenuItem(
          key: ValueKey('$label-option-$city'),
          value: city,
          child: Text(city, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ];
  }
}
