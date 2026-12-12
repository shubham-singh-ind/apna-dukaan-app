/// A shop owner account (created by an Apna Dukaan admin).
class Owner {
  const Owner({required this.id, required this.name, required this.username, this.phone, this.shopCount});

  final String id;
  final String name;
  final String username;
  final String? phone;
  final int? shopCount;

  factory Owner.fromJson(Map<String, dynamic> json) => Owner(
    id: json['id'] as String,
    name: json['name'] as String,
    username: json['username'] as String,
    phone: json['phone'] as String?,
    shopCount: json['shopCount'] as int?,
  );

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }
}
