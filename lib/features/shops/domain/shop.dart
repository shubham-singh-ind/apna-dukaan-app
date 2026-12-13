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
  const CategoryRef({required this.id, required this.name, this.iconUrl});
  final String id;
  final String name;

  /// Absolute URL of the icon uploaded in the admin; null = no icon (the app shows a generic one).
  final String? iconUrl;

  factory CategoryRef.fromJson(Map<String, dynamic> j) =>
      CategoryRef(id: j['id'] as String, name: j['name'] as String, iconUrl: j['iconUrl'] as String?);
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

/// One opening slot, "HH:MM" strings ("24:00" = until midnight).
typedef TimeSlot = ({String open, String close});

/// A mistake in a weekly schedule: on [day] (0 = Monday), a slot closes before it opens, or the
/// second slot starts before the first ends. Shown with `context.l10n.hoursProblem`.
typedef HoursProblem = ({int day, bool secondSlot});

/// Weekly schedule: day key (mon…sun) → 0–2 slots. Empty list = closed that day.
/// Same JSON shape as the backend (`src/lib/open-status.ts`): `{ "mon": [["09:00","21:00"]], … }`.
class WeeklyHours {
  const WeeklyHours(this.days);

  static const dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  final Map<String, List<TimeSlot>> days;

  /// Mon–Sat 9 AM – 9 PM, Sunday closed: a sensible starting point.
  static WeeklyHours get starter => WeeklyHours({
    for (final d in dayKeys) d: d == 'sun' ? const <TimeSlot>[] : const [(open: '09:00', close: '21:00')],
  });

  List<TimeSlot> operator [](String day) => days[day] ?? const [];

  WeeklyHours withDay(String day, List<TimeSlot> slots) => WeeklyHours({...days, day: List.unmodifiable(slots)});

  static WeeklyHours? fromJson(Object? j) {
    if (j is! Map) return null;
    return WeeklyHours({
      for (final d in dayKeys)
        d: [
          for (final s in (j[d] as List? ?? const []))
            if (s is List && s.length == 2) (open: s[0] as String, close: s[1] as String),
        ],
    });
  }

  Map<String, dynamic> toJson() => {
    for (final d in dayKeys)
      d: [
        for (final s in this[d]) [s.open, s.close],
      ],
  };

  /// First problem, or null if valid (mirrors the server's checks).
  HoursProblem? validate() {
    for (var i = 0; i < dayKeys.length; i++) {
      final slots = this[dayKeys[i]];
      for (final s in slots) {
        if (minutes(s.open) >= minutes(s.close)) return (day: i, secondSlot: false);
      }
      if (slots.length == 2 && minutes(slots[0].close) > minutes(slots[1].open)) return (day: i, secondSlot: true);
    }
    return null;
  }

  static int minutes(String t) {
    final p = t.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  static bool isAllDay(List<TimeSlot> slots) =>
      slots.length == 1 && slots[0].open == '00:00' && slots[0].close == '24:00';

  @override
  bool operator ==(Object other) =>
      other is WeeklyHours &&
      dayKeys.every((d) {
        final a = this[d], b = other[d];
        return a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);
      });

  @override
  int get hashCode => Object.hashAll([for (final d in dayKeys) ...this[d]]);
}

/// The next opening or closing: [offset] days from today (0 = today), [day] key, "HH:MM" [time].
typedef NextChange = ({bool opens, int offset, String day, String time});

/// What customers see, computed by the server (`openStatus` in the API).
/// [label] and [detail] are the server's English text; the app shows its own translation
/// built from [isOpen], [confirmed] and [next] (`context.l10n.statusLabel/statusDetail`).
class OpenStatus {
  const OpenStatus({
    required this.isOpen,
    required this.confirmed,
    required this.label,
    this.detail,
    this.next,
    this.setAt,
  });

  final bool isOpen;

  /// true = the owner set it today; false = a guess from the weekly hours.
  final bool confirmed;
  final String label;
  final String? detail;
  final NextChange? next;
  final DateTime? setAt;

  static OpenStatus? fromJson(Object? j) {
    if (j is! Map) return null;
    final n = j['next'];
    return OpenStatus(
      isOpen: j['isOpen'] as bool? ?? false,
      confirmed: j['confirmed'] as bool? ?? false,
      label: j['label'] as String? ?? '',
      detail: j['detail'] as String?,
      next: n is Map && n['time'] is String
          ? (
              opens: n['kind'] == 'opens',
              offset: (n['offset'] as num?)?.toInt() ?? 0,
              day: n['day'] as String? ?? '',
              time: n['time'] as String,
            )
          : null,
      setAt: DateTime.tryParse(j['setAt'] as String? ?? '')?.toLocal(),
    );
  }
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
    this.weeklyHours,
    this.openNow,
    this.openStatus,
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

  /// Weekly schedule, or null if not set.
  final WeeklyHours? weeklyHours;

  /// The owner's manual status for today (null = not set today; the server
  /// already drops yesterday's).
  final bool? openNow;

  /// What customers currently see, or null (no status today and no schedule).
  final OpenStatus? openStatus;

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
    weeklyHours: weeklyHours,
    openNow: openNow,
    openStatus: openStatus,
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
    weeklyHours: WeeklyHours.fromJson(j['weeklyHours']),
    openNow: j['openNow'] as bool?,
    openStatus: OpenStatus.fromJson(j['openStatus']),
  );
}

/// Editable fields, used for both "add shop" (all required ones set) and edits.
/// Opening hours and the timing note are edited separately (OpeningHoursScreen).
class ShopInput {
  const ShopInput({
    required this.name,
    required this.categoryId,
    required this.localityId,
    required this.address,
    this.description,
    this.phone,
    this.whatsapp,
  });

  final String name;
  final String categoryId;
  final String localityId;
  final String address;
  final String? description;
  final String? phone;
  final String? whatsapp;

  factory ShopInput.fromShop(Shop s) => ShopInput(
    name: s.name,
    categoryId: s.category.id,
    localityId: s.locality.id,
    address: s.address,
    description: s.description,
    phone: s.phone,
    whatsapp: s.whatsapp,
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
