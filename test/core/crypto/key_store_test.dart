import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatepass/core/crypto/key_store.dart';

void main() {
  late KeyStore keyStore;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    keyStore = KeyStore(const FlutterSecureStorage());
  });

  test('a saved private key can be read back', () async {
    final seed = List<int>.generate(32, (i) => i);

    await keyStore.savePrivateKey('event-1', seed);

    expect(await keyStore.readPrivateKey('event-1'), seed);
  });

  test('reading a key that was never saved returns null', () async {
    expect(await keyStore.readPrivateKey('missing'), isNull);
  });

  test('keys of different events are kept apart', () async {
    await keyStore.savePrivateKey('a', List<int>.filled(32, 1));
    await keyStore.savePrivateKey('b', List<int>.filled(32, 2));

    expect(await keyStore.readPrivateKey('a'), List<int>.filled(32, 1));
    expect(await keyStore.readPrivateKey('b'), List<int>.filled(32, 2));
  });

  test('a deleted key is gone', () async {
    await keyStore.savePrivateKey('event-1', List<int>.filled(32, 7));

    await keyStore.deletePrivateKey('event-1');

    expect(await keyStore.readPrivateKey('event-1'), isNull);
  });
}
