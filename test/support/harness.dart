import 'dart:convert';
import 'dart:typed_data';

import 'package:apna_dukaan_app/app/app.dart';
import 'package:apna_dukaan_app/core/images/photo_compressor.dart';
import 'package:apna_dukaan_app/core/location/location_service.dart';
import 'package:apna_dukaan_app/core/providers.dart';
import 'package:apna_dukaan_app/core/settings/language.dart';
import 'package:apna_dukaan_app/core/storage/token_storage.dart';
import 'package:apna_dukaan_app/features/auth/data/auth_repository.dart';
import 'package:apna_dukaan_app/features/shops/data/shops_repository.dart';
import 'package:apna_dukaan_app/features/shops/presentation/location_picker_screen.dart';
import 'package:apna_dukaan_app/features/shops/presentation/photos_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// A valid 1×1 PNG, so Image.memory can decode picked "photos".
final tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class FakeImagePicker extends ImagePicker {
  FakeImagePicker(this.names);
  final List<String> names;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async => [for (final n in names) XFile.fromData(tinyPng, name: n, path: '/picked/$n', mimeType: 'image/png')];
}

/// Real compression needs engine image decoding (async outside fake time), so widget tests "compress" by
/// halving the size. test/compressor_test.dart covers the real one.
class FakePhotoCompressor extends PhotoCompressor {
  const FakePhotoCompressor();

  @override
  Future<CompressedPhoto> compress(Uint8List input) async =>
      CompressedPhoto(bytes: input, width: 1, height: 1, originalSize: input.length * 2);
}

class FakeLocationService extends LocationService {
  const FakeLocationService(this.here);
  final LatLng here;

  @override
  Future<LatLng> current() async => here;
}

Future<void> pumpApp(
  WidgetTester tester, {
  required FakeShopsRepository shops,
  FakeAuthRepository? auth,
  String? savedToken,
  List<String> pickedPhotos = const ['front.png'],
  LatLng here = const LatLng(12.9716, 77.5946),
  LanguageStore? languages,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final List<Override> overrides = [
    tokenStorageProvider.overrideWithValue(MemoryTokenStorage(savedToken)),
    authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
    shopsRepositoryProvider.overrideWithValue(shops),
    mapTileUrlProvider.overrideWithValue(null), // no network in tests
    locationServiceProvider.overrideWithValue(FakeLocationService(here)),
    imagePickerProvider.overrideWithValue(FakeImagePicker(pickedPhotos)),
    photoCompressorProvider.overrideWithValue(const FakePhotoCompressor()),
    languageStoreProvider.overrideWithValue(languages ?? MemoryLanguageStore()),
  ];
  await tester.pumpWidget(ProviderScope(retry: (_, _) => null, overrides: overrides, child: const ApnaDukaanApp()));
  await tester.pumpAndSettle();
}

Future<void> signIn(WidgetTester tester, String password) async {
  await tester.enterText(find.byKey(const Key('login-username')), 'ramesh');
  await tester.enterText(find.byKey(const Key('login-password')), password);
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();
}

/// Scrolls the main list until [finder] is built and visible.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

/// Scrolls the main list until [finder] is built and visible, then taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
