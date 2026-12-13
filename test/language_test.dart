import 'package:apna_dukaan_app/core/settings/language.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';
import 'support/harness.dart';

void main() {
  testWidgets('pick Hindi on the login screen; the whole app follows and the choice is saved', (tester) async {
    final store = MemoryLanguageStore();
    await pumpApp(tester, shops: FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]), languages: store);
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-hi')));
    await tester.pumpAndSettle();

    expect(store.read(), 'hi');
    expect(find.text('फिर से स्वागत है'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget, reason: 'the button shows the current language');

    // Hindi validation and server errors.
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('अपना यूज़रनेम डालें'), findsOneWidget);
    await signIn(tester, 'wrong');
    expect(find.text('यूज़रनेम या पासवर्ड गलत है।'), findsOneWidget);

    await signIn(tester, 'secret123');
    expect(find.text('क्या अभी आपकी दुकान खुली है?'), findsOneWidget);
    expect(find.text('लाइव'), findsOneWidget);
  });

  testWidgets('a saved language is used from the first screen; switch back to English from Account', (tester) async {
    final store = MemoryLanguageStore('hi');
    await pumpApp(
      tester,
      savedToken: 'tok',
      shops: FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]),
      languages: store,
    );
    expect(find.text('क्या अभी आपकी दुकान खुली है?'), findsOneWidget);

    await tester.tap(find.byTooltip('खाता'));
    await tester.pumpAndSettle();
    expect(find.text('भाषा'), findsOneWidget);
    await tester.tap(find.byKey(const Key('account-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-en')));
    await tester.pumpAndSettle();

    expect(store.read(), 'en');
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });
}
