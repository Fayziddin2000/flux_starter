import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Synchronous-read token cache backed by secure storage.
///
/// Call [init] once at app startup. After that, [token] is available
/// synchronously which keeps interceptors simple (no awaits in
/// `onRequest`).
class TokenService {
  TokenService(this._storage);

  static const String _key = 'flux.access_token';

  final FlutterSecureStorage _storage;
  String? _cached;

  String? get token => _cached;

  bool get isAuthenticated => _cached != null && _cached!.isNotEmpty;

  Future<void> init() async {
    try {
      _cached = await _storage.read(key: _key);
    } catch (_) {
      // Keychain / Keystore unavailable — start unauthenticated.
      _cached = null;
    }
  }

  Future<void> save(String token) async {
    _cached = token;
    await _storage.write(key: _key, value: token);
  }

  Future<void> clear() async {
    _cached = null;
    await _storage.delete(key: _key);
  }
}
