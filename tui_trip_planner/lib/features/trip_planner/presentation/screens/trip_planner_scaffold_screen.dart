import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/screens/trip_planner_screen.dart';

class TripPlannerScaffoldScreen extends StatelessWidget {
  const TripPlannerScaffoldScreen({super.key, this.showMapTiles = true});

  final bool showMapTiles;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: TripPlannerScreen(showMapTiles: showMapTiles));
}
