import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/dependency_injection.dart';
import '../../../../config/themes/style_guide.dart';
import '../cubit/trip_planner_cubit.dart';
import 'trip_planner_screen.dart';

class TripPlannerScaffoldScreen extends StatelessWidget {
  const TripPlannerScaffoldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TripPlannerCubit>(
      create: (_) => sl<TripPlannerCubit>()..loadData(),
      child: Scaffold(
        backgroundColor: StyleGuide.backgroundColor,
        body: const TripPlannerScreen(),
      ),
    );
  }
}
