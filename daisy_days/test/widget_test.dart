
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:daisy_days/main.dart';
import 'package:daisy_days/providers/app_state.dart';

void main() {
  setUp(() {
    // Give each test its own empty SharedPreferences storage.
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpDaisyDaysApp(WidgetTester tester) async {
    // Create and initialize the app state before opening the app.
    final appState = AppState();
    await appState.loadData();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: appState,
        child: const DaisyDaysApp(),
      ),
    );

    await tester.pumpAndSettle();
  }

  testWidgets('Daisy Days displays its home screen', (
    WidgetTester tester,
  ) async {
    await pumpDaisyDaysApp(tester);

    expect(find.text('DAISY DAYS'), findsOneWidget);
    expect(find.text('Hello, lovely!'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('My Mood'), findsOneWidget);
  });

  testWidgets('Bottom navigation opens the Habits screen', (
    WidgetTester tester,
  ) async {
    await pumpDaisyDaysApp(tester);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Your Little Habits'), findsOneWidget);
    expect(find.text('Your daily progress'), findsOneWidget);
    expect(find.text("Today's self-care list"), findsOneWidget);
    expect(find.text('Add a little habit'), findsOneWidget);
  });

  testWidgets('Bottom navigation opens the Mood Journal screen', (
    WidgetTester tester,
  ) async {
    await pumpDaisyDaysApp(tester);

    await tester.tap(find.text('My Mood'));
    await tester.pumpAndSettle();

    expect(find.textContaining('My Mood Journal'), findsOneWidget);
  });
}
