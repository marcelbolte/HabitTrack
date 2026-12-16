import 'package:flutter_test/flutter_test.dart';
import 'package:habittrack/main.dart';
import 'package:habittrack/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App startet und zeigt die drei Bereiche', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await Store.load();
    await tester.pumpWidget(HabitApp(store: store));
    expect(find.text('Heute'), findsWidgets);
    expect(find.text('Monat'), findsWidgets);
    expect(find.text('Rückblick'), findsWidgets);
  });

  test('Haken setzen zählt eine Serie', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await Store.load();
    final h = s.goals.first;
    final today = dayOnly(DateTime.now());
    s.toggle(today.subtract(const Duration(days: 1)), h);
    s.toggle(today, h);
    expect(s.streak(h, today), 2);
  });
}
