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
