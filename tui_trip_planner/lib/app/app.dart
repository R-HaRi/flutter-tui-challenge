import 'package:material_ui/material_ui.dart';

import '../config/constants/app_constants.dart';
import '../config/themes/app_theme.dart';
import '../features/trip_planner/presentation/screens/trip_planner_scaffold_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const TripPlannerScaffoldScreen(),
    );
  }
}
