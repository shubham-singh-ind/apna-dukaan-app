import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/session_controller.dart';
import '../data/shops_repository.dart';
import '../domain/catalog.dart';
import '../domain/shop.dart';

/// The signed-in owner's shops. Screens read single shops from here
/// ([shopByIdProvider]) so an edit shows up everywhere at once.
class MyShopsController extends AsyncNotifier<List<Shop>> {
  @override
  Future<List<Shop>> build() {
    // Rebuild (and drop the old owner's data) whenever the session changes.
    ref.watch(currentOwnerProvider.select((o) => o?.id));
    return ref.read(shopsRepositoryProvider).myShops();
  }

  Future<void> refresh() async {
    final next = await AsyncValue.guard(() => ref.read(shopsRepositoryProvider).myShops());
    // Keep showing the old list if a pull-to-refresh fails.
    if (next.hasError && state.hasValue) throw next.error!;
    state = next;
  }

  Future<Shop> create(ShopInput input) async {
    final shop = await ref.read(shopsRepositoryProvider).create(input);
    _put(shop, prepend: true);
    return shop;
  }

  /// PATCH only [changes]; returns the updated shop.
  Future<Shop> updateShop(String id, Map<String, dynamic> changes) async {
    final shop = await ref.read(shopsRepositoryProvider).update(id, changes);
    _put(shop);
    return shop;
  }

  /// "Open now" / "Closed now" for today, or null to go back to the usual hours.
  Future<Shop> setOpenNow(String id, bool? open) async {
    final shop = await ref.read(shopsRepositoryProvider).setOpenNow(id, open);
    _put(shop);
    return shop;
  }

  /// Save the weekly schedule (null clears it) and the free-text timing note.
  Future<Shop> setHours(String id, WeeklyHours? hours, String? note) => updateShop(id, {
    'weeklyHours': hours?.toJson(),
    'hours': (note == null || note.trim().isEmpty) ? null : note.trim(),
  });

  /// Set (or clear, with nulls) the map pin.
  Future<Shop> setLocation(String id, double? lat, double? lng) => updateShop(id, {'lat': lat, 'lng': lng});

  /// Upload one photo, then reload the shop so the list and cover update.
  Future<void> uploadPhoto(
    String shopId, {
    required List<int> bytes,
    required String filename,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async {
    final repo = ref.read(shopsRepositoryProvider);
    await repo.uploadPhoto(shopId, bytes: bytes, filename: filename, contentType: contentType, onProgress: onProgress);
    await reloadShop(shopId);
  }

  Future<void> deletePhoto(String shopId, String photoId) async {
    final current = _find(shopId);
    if (current != null) _put(current.withPhotos(current.photos.where((p) => p.id != photoId).toList()));
    try {
      await ref.read(shopsRepositoryProvider).deletePhoto(shopId, photoId);
    } finally {
      await reloadShop(shopId);
    }
  }

  /// Optimistic: shows the new order at once, rolls back if the server refuses.
  Future<void> reorderPhotos(String shopId, List<String> ids) async {
    final current = _find(shopId);
    if (current != null) {
      final byId = {for (final p in current.photos) p.id: p};
      _put(current.withPhotos([for (final id in ids) ?byId[id]]));
    }
    try {
      _put(await ref.read(shopsRepositoryProvider).reorderPhotos(shopId, ids));
    } catch (_) {
      if (current != null) _put(current);
      rethrow;
    }
  }

  Future<Shop> reloadShop(String id) async {
    final shop = await ref.read(shopsRepositoryProvider).shop(id);
    _put(shop);
    return shop;
  }

  Shop? _find(String id) {
    for (final s in state.value ?? const <Shop>[]) {
      if (s.id == id) return s;
    }
    return null;
  }

  void _put(Shop shop, {bool prepend = false}) {
    final list = [...?state.value];
    final i = list.indexWhere((s) => s.id == shop.id);
    if (i >= 0) {
      list[i] = shop;
    } else if (prepend) {
      list.insert(0, shop);
    } else {
      list.add(shop);
    }
    state = AsyncData(list);
  }
}

final myShopsProvider = AsyncNotifierProvider<MyShopsController, List<Shop>>(MyShopsController.new);

/// One of my shops by id (null once loaded = not mine / not found).
final shopByIdProvider = Provider.family<AsyncValue<Shop?>, String>((ref, id) {
  return ref.watch(myShopsProvider).whenData((shops) {
    for (final s in shops) {
      if (s.id == id) return s;
    }
    return null;
  });
});

final catalogProvider = FutureProvider<Catalog>((ref) => ref.read(shopsRepositoryProvider).catalog());
