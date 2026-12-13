enum ShopStatus {
  pending,
  approved,
  rejected;

  static ShopStatus parse(String? value) => switch (value) {
    'PENDING' => ShopStatus.pending,
    'REJECTED' => ShopStatus.rejected,
    _ => ShopStatus.approved,
  };
}

class CategoryRef {
  const CategoryRef({required this.id, required this.name});
  final String id;
  final String name;

  factory CategoryRef.fromJson(Map<String, dynamic> j) => CategoryRef(id: j['id'] as String, name: j['name'] as String);
}

class LocalityRef {
  const LocalityRef({required this.id, required this.name, required this.city, this.pincode});
  final String id;
  final String name;
  final String city;
  final String? pincode;

  String get label => '$name, $city';

  factory LocalityRef.fromJson(Map<String, dynamic> j) => LocalityRef(
    id: j['id'] as String,
    name: j['name'] as String,
    city: j['city'] as String,
    pincode: j['pincode'] as String?,
  );
}

class ShopPhoto {
  const ShopPhoto({required this.id, required this.url, required this.sort});
  final String id;
  final String url;
  final int sort;

  factory ShopPhoto.fromJson(Map<String, dynamic> j) =>
      ShopPhoto(id: j['id'] as String, url: j['url'] as String, sort: (j['sort'] as num?)?.toInt() ?? 0);
}

/// A shop as the owner API returns it (`OwnerShop` in the backend docs/API.md).
class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.address,
    required this.status,
    required this.isActive,
    required this.verified,
    required this.category,
    required this.locality,
    required this.photos,
    this.description,
    this.lat,
    this.lng,
    this.phone,
    this.whatsapp,
    this.hours,
    this.rejectedReason,
    this.publicUrl,
  });

  final String id;
  final String name;
  final String? description;
  final String address;
  final double? lat;
  final double? lng;
  final String? phone;
  final String? whatsapp;
  final String? hours;
  final ShopStatus status;
  final String? rejectedReason;
  final bool isActive;
  final bool verified;
  final CategoryRef category;
  final LocalityRef locality;
  final List<ShopPhoto> photos;
  final String? publicUrl;

  /// Max photos per shop (enforced by the server too).
  static const maxPhotos = 10;

  String? get coverUrl => photos.isEmpty ? null : photos.first.url;
  bool get hasLocation => lat != null && lng != null;
  bool get isLive => status == ShopStatus.approved && isActive;

  /// Same shop with a different photo order (used for optimistic reordering).
  Shop withPhotos(List<ShopPhoto> next) => Shop(
    id: id,
    name: name,
    description: description,
    address: address,
    lat: lat,
    lng: lng,
    phone: phone,
    whatsapp: whatsapp,
    hours: hours,
    status: status,
    rejectedReason: rejectedReason,
    isActive: isActive,
    verified: verified,
    category: category,
    locality: locality,
    photos: List.unmodifiable(next),
    publicUrl: publicUrl,
  );

  factory Shop.fromJson(Map<String, dynamic> j) => Shop(
    id: j['id'] as String,
    name: j['name'] as String,
    description: j['description'] as String?,
    address: j['address'] as String,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    phone: j['phone'] as String?,
    whatsapp: j['whatsapp'] as String?,
    hours: j['hours'] as String?,
    status: ShopStatus.parse(j['status'] as String?),
    rejectedReason: j['rejectedReason'] as String?,
    isActive: j['isActive'] as bool? ?? true,
    verified: j['verified'] as bool? ?? false,
    category: CategoryRef.fromJson(j['category'] as Map<String, dynamic>),
    locality: LocalityRef.fromJson(j['locality'] as Map<String, dynamic>),
    photos: ((j['photos'] as List?) ?? const [])
        .map((p) => ShopPhoto.fromJson(p as Map<String, dynamic>))
        .toList(growable: false),
    publicUrl: j['publicUrl'] as String?,
  );
}

/// Editable fields, used for both "add shop" (all required ones set) and edits.
class ShopInput {
  const ShopInput({
    required this.name,
    required this.categoryId,
    required this.localityId,
    required this.address,
    this.description,
    this.phone,
    this.whatsapp,
    this.hours,
  });

  final String name;
  final String categoryId;
  final String localityId;
  final String address;
  final String? description;
  final String? phone;
  final String? whatsapp;
  final String? hours;

  factory ShopInput.fromShop(Shop s) => ShopInput(
    name: s.name,
    categoryId: s.category.id,
    localityId: s.locality.id,
    address: s.address,
    description: s.description,
    phone: s.phone,
    whatsapp: s.whatsapp,
    hours: s.hours,
  );

  /// Blank optional text is sent as null, which clears it on the server.
  Map<String, dynamic> toJson() => {
    'name': name,
    'categoryId': categoryId,
    'localityId': localityId,
    'address': address,
    'description': _blankToNull(description),
    'phone': _blankToNull(phone),
    'whatsapp': _blankToNull(whatsapp),
    'hours': _blankToNull(hours),
  };

  /// Only the fields that differ from [original] (for PATCH).
  Map<String, dynamic> diff(ShopInput original) {
    final now = toJson();
    final before = original.toJson();
    return {
      for (final e in now.entries)
        if (e.value != before[e.key]) e.key: e.value,
    };
  }

  static String? _blankToNull(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
}
