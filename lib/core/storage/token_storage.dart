import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the owner's session token lives. Keychain / Keystore on phones,
/// encrypted browser storage on web. Cached in memory after the first read.
abstract class TokenStorage {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'owner_token';
  final FlutterSecureStorage _storage;
  String? _cache;
  bool _loaded = false;

  @override
  Future<String?> read() async {
    if (!_loaded) {
      try {
        _cache = await _storage.read(key: _key);
      } catch (_) {
        _cache = null; // corrupted / unavailable storage → treat as signed out
      }
      _loaded = true;
    }
    return _cache;
  }

  @override
  Future<void> write(String token) async {
    _cache = token;
    _loaded = true;
    await _storage.write(key: _key, value: token);
  }

  @override
  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    await _storage.delete(key: _key);
  }
}

/// For tests.
class MemoryTokenStorage implements TokenStorage {
  MemoryTokenStorage([this._token]);
  String? _token;

  @override
  Future<String?> read() async => _token;
  @override
  Future<void> write(String token) async => _token = token;
  @override
  Future<void> clear() async => _token = null;
}
