import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps each event's private signing key in secure storage
/// (Keychain on iOS, Keystore-backed encryption on Android).
class KeyStore {
  KeyStore(this._storage);

  final FlutterSecureStorage _storage;

  String _keyFor(String eventId) => 'event_private_key_$eventId';

  Future<void> savePrivateKey(String eventId, List<int> privateSeed) {
    return _storage.write(
      key: _keyFor(eventId),
      value: base64Encode(privateSeed),
    );
  }

  Future<List<int>?> readPrivateKey(String eventId) async {
    final value = await _storage.read(key: _keyFor(eventId));
    if (value == null) return null;
    return base64Decode(value);
  }

  Future<void> deletePrivateKey(String eventId) {
    return _storage.delete(key: _keyFor(eventId));
  }
}
