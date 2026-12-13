import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';
import 'support/harness.dart';

void main() {
  testWidgets('open / closed: tap Open, then go back to usual hours', (tester) async {
    final repo = FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]);
    await pumpApp(tester, savedToken: 'tok', shops: repo);

    expect(find.text('Are you open right now?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-now-open')));
    await tester.pumpAndSettle();

    expect(repo.openNowCalls, [true]);
    expect(find.text('Your shop is open'), findsOneWidget);
    expect(find.text('Customers now see your shop as open.'), findsOneWidget);
    expect(find.textContaining('Open now'), findsWidgets);

    await tester.tap(find.byKey(const Key('open-now-closed')));
    await tester.pumpAndSettle();
    expect(repo.openNowCalls, [true, false]);
    expect(find.text('Your shop is closed'), findsOneWidget);

    await tester.tap(find.text('Use my usual hours'));
    await tester.pumpAndSettle();
    expect(repo.openNowCalls, [true, false, null]);
    expect(find.text('Are you open right now?'), findsOneWidget);
  });

  testWidgets('opening hours: start from common hours, open Sunday, save', (tester) async {
    final repo = FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]);
    await pumpApp(tester, savedToken: 'tok', shops: repo);

    await tester.tap(find.text('Add opening hours').first);
    await tester.pumpAndSettle();
    expect(find.textContaining("We've filled in common hours"), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('hours-sun-switch')), 200);
    await tester.tap(find.byKey(const Key('hours-sun-switch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hours-save')));
    await tester.pumpAndSettle();

    expect(repo.updates.single['hours'], isNull);
    final week = repo.updates.single['weeklyHours'] as Map<String, dynamic>;
    expect(week['mon'], [
      ['09:00', '21:00'],
    ]);
    expect(week['sun'], [
      ['09:00', '21:00'],
    ]);
    expect(find.text('Opening hours saved.'), findsOneWidget);
    expect(find.text('Edit opening hours'), findsOneWidget);
  });
}
