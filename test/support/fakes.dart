import 'package:apna_dukaan_app/core/network/api_exception.dart';
import 'package:apna_dukaan_app/features/auth/data/auth_repository.dart';
import 'package:apna_dukaan_app/features/auth/domain/owner.dart';
import 'package:apna_dukaan_app/features/shops/data/shops_repository.dart';
import 'package:apna_dukaan_app/features/shops/domain/catalog.dart';
import 'package:apna_dukaan_app/features/shops/domain/shop.dart';

const owner = Owner(id: 'o1', name: 'Ramesh Kumar', username: 'ramesh');

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.meError});
  final ApiException? meError;

  @override
  Future<LoginResult> login(String username, String password) async {
    if (password != 'secret123') throw const ApiException('Wrong username or password.', statusCode: 401);
    return const LoginResult('tok', owner);
  }

  @override
  Future<Owner> me() async {
    if (meError != null) throw meError!;
    return owner;
  }

  @override
  Future<String> changePassword(String currentPassword, String newPassword) async => 'tok2';
}

Shop shopFixture(String id, String name, {ShopStatus status = ShopStatus.approved}) => Shop(
  id: id,
  name: name,
  address: '12 MG Road',
  status: status,
  isActive: true,
  verified: false,
  category: const CategoryRef(id: 'c1', name: 'Grocery'),
  locality: const LocalityRef(id: 'l1', name: 'Indiranagar', city: 'Bengaluru'),
  photos: const [],
);

/// [old] with PATCH-style [changes] applied (only the fields the tests use).
Shop applyChanges(Shop old, Map<String, dynamic> changes) => copyShop(
  old,
  name: changes['name'] as String?,
  lat: changes.containsKey('lat') ? (changes['lat'] as num?)?.toDouble() : old.lat,
  lng: changes.containsKey('lng') ? (changes['lng'] as num?)?.toDouble() : old.lng,
  hours: changes.containsKey('hours') ? changes['hours'] as String? : old.hours,
  weeklyHours: changes.containsKey('weeklyHours') ? WeeklyHours.fromJson(changes['weeklyHours']) : old.weeklyHours,
  status: old.status == ShopStatus.rejected ? ShopStatus.pending : old.status,
);

Shop copyShop(
  Shop old, {
  String? name,
  double? lat,
  double? lng,
  String? hours,
  WeeklyHours? weeklyHours,
  ShopStatus? status,
  bool? openNow,
  OpenStatus? openStatus,
  bool clearOpenStatus = false,
}) => Shop(
  id: old.id,
  name: name ?? old.name,
  address: old.address,
  status: status ?? old.status,
  isActive: old.isActive,
  verified: old.verified,
  category: old.category,
  locality: old.locality,
  photos: old.photos,
  // Null keeps the old value (tests never clear these).
  lat: lat ?? old.lat,
  lng: lng ?? old.lng,
  phone: old.phone,
  whatsapp: old.whatsapp,
  hours: hours ?? old.hours,
  weeklyHours: weeklyHours ?? old.weeklyHours,
  openNow: clearOpenStatus ? null : (openNow ?? old.openNow),
  openStatus: clearOpenStatus ? null : (openStatus ?? old.openStatus),
);

class FakeShopsRepository implements ShopsRepository {
  FakeShopsRepository(this.shops);
  List<Shop> shops;
  final updates = <Map<String, dynamic>>[];
  final uploads = <String>[];
  final reorders = <List<String>>[];
  final deletes = <String>[];
  var _photoSeq = 0;

  @override
  Future<List<Shop>> myShops() async => shops;

  @override
  Future<Shop> shop(String id) async => shops.firstWhere((s) => s.id == id);

  @override
  Future<Shop> create(ShopInput input) async {
    final shop = shopFixture('new', input.name, status: ShopStatus.pending);
    shops = [shop, ...shops];
    return shop;
  }

  @override
  Future<Shop> update(String id, Map<String, dynamic> changes) async {
    updates.add(changes);
    final updated = applyChanges(shops.firstWhere((s) => s.id == id), changes);
    _replace(updated);
    return updated;
  }

  @override
  Future<ShopPhoto> uploadPhoto(
    String shopId, {
    required List<int> bytes,
    required String filename,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async {
    uploads.add('$filename:$contentType');
    onProgress?.call(1);
    final shop = shops.firstWhere((s) => s.id == shopId);
    final photo = ShopPhoto(id: 'p${_photoSeq++}', url: 'https://example.test/$filename', sort: shop.photos.length);
    _replace(shop.withPhotos([...shop.photos, photo]));
    return photo;
  }

  @override
  Future<void> deletePhoto(String shopId, String photoId) async {
    deletes.add(photoId);
    final shop = shops.firstWhere((s) => s.id == shopId);
    _replace(shop.withPhotos(shop.photos.where((p) => p.id != photoId).toList()));
  }

  @override
  Future<Shop> reorderPhotos(String shopId, List<String> ids) async {
    reorders.add(ids);
    final shop = shops.firstWhere((s) => s.id == shopId);
    final byId = {for (final p in shop.photos) p.id: p};
    final updated = shop.withPhotos([for (final id in ids) byId[id]!]);
    _replace(updated);
    return updated;
  }

  final openNowCalls = <bool?>[];

  @override
  Future<Shop> setOpenNow(String shopId, bool? open) async {
    openNowCalls.add(open);
    final old = shops.firstWhere((s) => s.id == shopId);
    final status = open == null
        ? null
        : OpenStatus(isOpen: open, confirmed: true, label: open ? 'Open now' : 'Closed now', setAt: DateTime.now());
    final updated = copyShop(old, openNow: open, openStatus: status, clearOpenStatus: open == null);
    _replace(updated);
    return updated;
  }

  void _replace(Shop shop) => shops = [for (final s in shops) s.id == shop.id ? shop : s];

  @override
  Future<Catalog> catalog() async => const Catalog(
    categories: [
      CategoryRef(id: 'c1', name: 'Grocery'),
      CategoryRef(id: 'c2', name: 'Medical Store', iconUrl: 'http://localhost/uploads/categories/med.png'),
    ],
    localities: [LocalityRef(id: 'l1', name: 'Indiranagar', city: 'Bengaluru')],
  );
}
