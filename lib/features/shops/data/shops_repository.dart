import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers.dart';
import '../domain/catalog.dart';
import '../domain/shop.dart';

/// `/api/v1/owner/shops*` plus the public category/locality lists.
class ShopsRepository {
  ShopsRepository(this._api);
  final ApiClient _api;

  Future<List<Shop>> myShops() async {
    final list = await _api.get('/owner/shops') as List;
    return list.map((j) => Shop.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<Shop> shop(String id) async => Shop.fromJson(await _api.get('/owner/shops/$id') as Map<String, dynamic>);

  Future<Shop> create(ShopInput input) async =>
      Shop.fromJson(await _api.post('/owner/shops', body: input.toJson()) as Map<String, dynamic>);

  Future<Shop> update(String id, Map<String, dynamic> changes) async =>
      Shop.fromJson(await _api.patch('/owner/shops/$id', body: changes) as Map<String, dynamic>);

  Future<Catalog> catalog() async {
    final results = await Future.wait([_api.get('/categories'), _api.get('/localities')]);
    return Catalog(
      categories: (results[0] as List).map((j) => CategoryRef.fromJson(j as Map<String, dynamic>)).toList(),
      localities: (results[1] as List).map((j) => LocalityRef.fromJson(j as Map<String, dynamic>)).toList(),
    );
  }
}

final shopsRepositoryProvider = Provider<ShopsRepository>((ref) => ShopsRepository(ref.watch(apiClientProvider)));
