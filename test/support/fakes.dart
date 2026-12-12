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

class FakeShopsRepository implements ShopsRepository {
  FakeShopsRepository(this.shops);
  List<Shop> shops;
  final updates = <Map<String, dynamic>>[];

  @override
  Future<List<Shop>> myShops() async => shops;

  @override
  Future<Shop> shop(String id) async => shops.firstWhere((s) => s.id == id);

  @override
  Future<Shop> create(ShopInput input) async => shopFixture('new', input.name, status: ShopStatus.pending);

  @override
  Future<Shop> update(String id, Map<String, dynamic> changes) async {
    updates.add(changes);
    final old = shops.firstWhere((s) => s.id == id);
    final updated = shopFixture(id, (changes['name'] as String?) ?? old.name);
    shops = [for (final s in shops) s.id == id ? updated : s];
    return updated;
  }

  @override
  Future<Catalog> catalog() async => const Catalog(
    categories: [CategoryRef(id: 'c1', name: 'Grocery')],
    localities: [LocalityRef(id: 'l1', name: 'Indiranagar', city: 'Bengaluru')],
  );
}
