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

  /// Upload one photo (already resized on the device). Returns the new photo.
  Future<ShopPhoto> uploadPhoto(
    String shopId, {
    required List<int> bytes,
    required String filename,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async => ShopPhoto.fromJson(
    await _api.upload(
      '/owner/shops/$shopId/photos',
      bytes: bytes,
      filename: filename,
      contentType: contentType,
      onProgress: onProgress,
    ) as Map<String, dynamic>,
  );

  Future<void> deletePhoto(String shopId, String photoId) => _api.delete('/owner/shops/$shopId/photos/$photoId');

  /// [ids] must list every photo of the shop once; the first becomes the cover.
  Future<Shop> reorderPhotos(String shopId, List<String> ids) async =>
      Shop.fromJson(await _api.put('/owner/shops/$shopId/photos/order', body: {'ids': ids}) as Map<String, dynamic>);

  /// Today's manual status: true = open, false = closed, null = use usual hours.
  Future<Shop> setOpenNow(String shopId, bool? open) async =>
      Shop.fromJson(await _api.put('/owner/shops/$shopId/open-status', body: {'open': open}) as Map<String, dynamic>);

  Future<Catalog> catalog() async {
    final results = await Future.wait([_api.get('/categories'), _api.get('/localities')]);
    return Catalog(
      categories: (results[0] as List).map((j) => CategoryRef.fromJson(j as Map<String, dynamic>)).toList(),
      localities: (results[1] as List).map((j) => LocalityRef.fromJson(j as Map<String, dynamic>)).toList(),
    );
  }
}

final shopsRepositoryProvider = Provider<ShopsRepository>((ref) => ShopsRepository(ref.watch(apiClientProvider)));
