import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/shared_widgets/tp_button.dart';
import 'package:tui_trip_planner/shared_widgets/tp_progress_indicator.dart';

void main() {
  testWidgets('TpButton blocks an otherwise enabled action while loading', (
    tester,
  ) async {
    var taps = 0;

    Future<void> show({required bool loading}) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TpButton(
            label: 'Search',
            variant: TpButtonVariant.outlined,
            isLoading: loading,
            loadingSemanticsLabel: 'Searching',
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    final button = find.text('Search');
    await show(loading: false);
    await tester.tap(button);
    expect(taps, 1);

    await show(loading: true);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
    expect(find.byType(TpProgressIndicator), findsOneWidget);
    expect(taps, 1);
  });
}
