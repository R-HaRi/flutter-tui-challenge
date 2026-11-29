import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/app/app.dart';
import 'package:tui_trip_planner/app/app_error_handler.dart';
import 'package:tui_trip_planner/app/dependency_injection.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppErrorHandler.configure();
  configureDependencies();
  runApp(App(createPlanner: () => sl<TripPlannerCubit>()));
}
