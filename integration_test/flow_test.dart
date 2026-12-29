import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:capital_guide/access.dart';
import 'package:capital_guide/routes/app_routes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('profile and markets', (t) async {
    await t.pumpWidget(
        MaterialApp(home: const Access(), routes: AppRoutes.routes));
    await t.pumpAndSettle();
    Future<void> tap(String s) async {
      final f = find.text(s);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> waitFor(String s) async {
      for (int i = 0;
          i < 200 && find.textContaining(s).evaluate().isEmpty;
          i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      expect(find.textContaining(s), findsWidgets);
      await t.pumpAndSettle();
    }

    final id = 'demo${DateTime.now().millisecondsSinceEpoch}';
    Future<void> credentials(String pw) async {
      await t.enterText(find.byType(TextField).first, id);
      await t.enterText(find.byType(TextField).last, pw);
    }

    await SharedPreferences.getInstance();
    await t.pumpAndSettle();
    if (find.text('First time? Register').evaluate().isNotEmpty)
      await tap('First time? Register');
    await credentials('TestOnly_123');
    await tap('Register');
    await waitFor('Registered.');
    await credentials('TestOnly_124');
    await tap('Sign in');
    await waitFor('Incorrect username');
    await credentials('TestOnly_123');
    await tap('Sign in');
    await waitFor('Your money profile');
    final data = [
      'Study',
      '45000',
      '18000',
      '0',
      '30000',
      '250000',
      '20000',
      '12',
      '3'
    ];
    for (int i = 0; i < data.length; i++) {
      final f = find.byKey(ValueKey('input$i'));
      await t.ensureVisible(f);
      await t.enterText(f, data[i]);
    }
    await t.testTextInput.receiveAction(TextInputAction.done);
    await tap('Build my plan');
    await waitFor('Your financial plan');
    await tap('Sign out');
    await credentials('TestOnly_123');
    await tap('Sign in');
    await waitFor('Your financial plan');
    expect(find.textContaining('27,000'), findsWidgets);
    await waitFor('NIFTY 50'); expect(find.text('Build accessible savings first'),findsOneWidget); await tap('NSE market');
    await t.pumpAndSettle(const Duration(milliseconds: 300));
    debugPrint(
        'NSE RESULT: ${find.textContaining("NSE •").evaluate().map((e) => (e.widget as Text).data)}');
    expect(find.text('NIFTY 50'), findsWidgets);
    await t.pageBack();
    await t.pumpAndSettle();
    for (final pair in {
      'Finance chat • offline': 'Financial Advisor',
      'Portfolio planning • example data': 'Portfolio Planning'
    }.entries) {
      await t.scrollUntilVisible(find.text(pair.key), 350,
          scrollable: find.byType(Scrollable).first);
      await tap(pair.key);
      await waitFor(pair.value);
      Navigator.of(t.element(find.text(pair.value))).pop();
      await t.pumpAndSettle();
    }
  });
}

