import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/themes/app_theme.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/cubit/trip_planner_cubit.dart';
import 'package:tui_trip_planner/features/trip_planner/presentation/screens/trip_planner_scaffold_screen.dart';
import 'package:tui_trip_planner/l10n/app_localizations.dart';
import 'package:tui_trip_planner/l10n/localization_delegates.dart';

class App extends StatelessWidget {
  const App({super.key, required this.createPlanner, this.showMapTiles = true});

  final TripPlannerCubit Function() createPlanner;
  final bool showMapTiles;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: BlocProvider(
        create: (_) => createPlanner()..loadData(),
        child: TripPlannerScaffoldScreen(showMapTiles: showMapTiles),
      ),
    );
  }
}
