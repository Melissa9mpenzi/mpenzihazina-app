import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mpenzi_hazina/widgets/goal_progress.dart';

void main() {
  testWidgets('shows progress toward the event target', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GoalProgress(collected: 2500, target: 10000, percent: 25),
        ),
      ),
    );

    expect(find.text('25%'), findsOneWidget);
    expect(find.text('UGX 2,500'), findsOneWidget);
    expect(find.text('raised of UGX 10,000 goal'), findsOneWidget);
    expect(find.text('UGX 7,500 to go'), findsOneWidget);
  });

  testWidgets('handles events without a target', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GoalProgress(collected: 2500, target: 0, percent: 0),
        ),
      ),
    );

    expect(find.text('No goal'), findsOneWidget);
    expect(find.text('No fundraising goal set'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
  });
}
