import 'package:apna_dukaan_app/features/shops/domain/shop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';
import 'support/harness.dart';

void main() {
  testWidgets('photos: add from gallery, make cover, delete', (tester) async {
    final repo = FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]);
    await pumpApp(tester, savedToken: 'tok', shops: repo, pickedPhotos: ['front.png', 'inside.png']);

    await tapVisible(tester, find.text('Photos'));
    expect(find.textContaining('Add your shop front'), findsOneWidget);

    await tester.tap(find.byKey(const Key('photos-add-empty')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    // Photos are compressed to JPEG before upload, and the owner is told how much smaller they got.
    expect(repo.uploads, ['front.jpg:image/jpeg', 'inside.jpg:image/jpeg']);
    expect(find.textContaining('Made smaller for faster upload'), findsOneWidget);
    expect(find.text('2 of ${Shop.maxPhotos} photos'), findsOneWidget);
    expect(find.text('Cover'), findsOneWidget);

    // Second photo → make it the cover.
    await tester.tap(find.byKey(const ValueKey('p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make cover photo'));
    await tester.pumpAndSettle();
    expect(repo.reorders, [
      ['p1', 'p0'],
    ]);
    expect(find.text('Cover photo updated.'), findsOneWidget);

    // Delete it again (confirm dialog).
    await tester.tap(find.byKey(const ValueKey('p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(repo.deletes, ['p1']);
    expect(find.text('1 of ${Shop.maxPhotos} photos'), findsOneWidget);
  });

  testWidgets('photos: long-press and drag moves a photo to the drop position', (tester) async {
    final shop = shopFixture(
      's1',
      'Sharma General Store',
    ).withPhotos([for (var i = 0; i < 3; i++) ShopPhoto(id: 'p$i', url: 'https://example.test/$i.jpg', sort: i)]);
    final repo = FakeShopsRepository([shop]);
    await pumpApp(tester, savedToken: 'tok', shops: repo);
    await tapVisible(tester, find.text('Photos'));

    // Cover (p0) forward onto the last photo → it becomes last.
    final gesture = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('p0'))));
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.moveTo(tester.getCenter(find.byKey(const ValueKey('p2'))));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repo.reorders, [
      ['p1', 'p2', 'p0'],
    ]);
  });

  testWidgets('location: use my location, then save', (tester) async {
    final repo = FakeShopsRepository([shopFixture('s1', 'Sharma General Store')]);
    await pumpApp(tester, savedToken: 'tok', shops: repo);

    await tapVisible(tester, find.text('Map location'));
    expect(find.text('Where is your shop?'), findsOneWidget);

    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();
    expect(find.text('12.97160, 77.59460'), findsOneWidget);

    await tester.tap(find.byKey(const Key('location-save')));
    await tester.pumpAndSettle();
    expect(repo.updates, [
      {'lat': 12.9716, 'lng': 77.5946},
    ]);
    expect(find.text('Location saved.'), findsOneWidget);
    expect(find.text('Customers can get directions to your shop.'), findsOneWidget);
  });

  testWidgets('add a shop: details → photos → location → sent for review', (tester) async {
    final repo = FakeShopsRepository([]);
    await pumpApp(tester, savedToken: 'tok', shops: repo);

    await tester.tap(find.text('Add your shop'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 3'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('shop-name')), 'Gupta Medicals');
    await tester.tap(find.byKey(const Key('shop-category')));
    await tester.pumpAndSettle();
    // The category with an uploaded icon shows it; the one without gets the generic icon.
    expect(find.byKey(const Key('category-icon-c2')), findsWidgets);
    expect(find.byIcon(Icons.category_outlined), findsWidgets);
    await tester.tap(find.text('Medical Store').last);
    await tester.pumpAndSettle();
    expect(find.text('Medical Store'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('shop-address')), '4 Station Road');
    await tester.ensureVisible(find.byKey(const Key('shop-locality')));
    await tester.tap(find.byKey(const Key('shop-locality')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Indiranagar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shop-form-save')));
    await tester.pumpAndSettle();

    // Step 2: photos.
    expect(find.text('STEP 2 OF 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('photos-add-empty')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('photos-next')));
    await tester.pumpAndSettle();

    // Step 3: location.
    expect(find.text('STEP 3 OF 3'), findsOneWidget);
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('location-save')));
    await tester.pumpAndSettle();

    expect(find.text('Sent for review'), findsOneWidget);
    expect(find.text('1 added'), findsOneWidget);
    expect(find.text('Pinned'), findsOneWidget);

    await tester.tap(find.byKey(const Key('submitted-done')));
    await tester.pumpAndSettle();
    expect(find.textContaining("We're reviewing your shop"), findsOneWidget);
  });
}
