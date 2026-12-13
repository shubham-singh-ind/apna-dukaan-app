import 'package:apna_dukaan_app/core/network/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apna_dukaan_app/features/shops/domain/shop.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';
import 'support/harness.dart';

void main() {
  testWidgets('signed out → login; validation and wrong password are shown', (tester) async {
    await pumpApp(tester, shops: FakeShopsRepository([]));
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await signIn(tester, 'wrong');
    expect(find.text('Wrong username or password.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('one shop → opens it directly after sign in', (tester) async {
    await pumpApp(tester, shops: FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]));
    await signIn(tester, 'secret123');
    expect(find.text('Sharma General Store'), findsWidgets);
    expect(find.text('Live'), findsOneWidget);
    expect(find.text('Are you open right now?'), findsOneWidget);
    await scrollTo(tester, find.text('Complete your shop profile'));
    expect(find.text('Complete your shop profile'), findsOneWidget);
    expect(find.text('My shops'), findsNothing);
  });

  testWidgets('several shops → list, then tap opens the shop', (tester) async {
    await pumpApp(
      tester,
      savedToken: 'tok',
      shops: FakeShopsRepository([
        shopFixture('s1', 'Sharma General Store'),
        shopFixture('s2', 'Gupta Medicals', status: ShopStatus.pending),
      ]),
    );
    expect(find.text('My shops'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);

    await tester.tap(find.text('Gupta Medicals'));
    await tester.pumpAndSettle();
    expect(find.textContaining("We're reviewing your shop"), findsOneWidget);
  });

  testWidgets('edit details sends only changed fields and updates the home screen', (tester) async {
    final repo = FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]);
    await pumpApp(tester, savedToken: 'tok', shops: repo);

    await tapVisible(tester, find.text('Shop details'));
    final save = find.byKey(const Key('shop-form-save'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull, reason: 'nothing changed yet');

    await tester.enterText(find.byKey(const Key('shop-name')), 'Sharma Kirana');
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(repo.updates, [
      {'name': 'Sharma Kirana'},
    ]);
    expect(find.text('Changes saved.'), findsOneWidget);
    expect(find.text('Sharma Kirana'), findsWidgets);
  });

  testWidgets('saved token rejected by the server → login with a notice', (tester) async {
    await pumpApp(
      tester,
      savedToken: 'old',
      auth: FakeAuthRepository(meError: const ApiException('Please sign in again.', statusCode: 401)),
      shops: FakeShopsRepository([]),
    );
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('You were signed out. Please sign in again.'), findsOneWidget);
  });
}
