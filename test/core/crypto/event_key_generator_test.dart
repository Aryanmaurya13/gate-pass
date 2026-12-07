import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatepass/core/crypto/event_key_generator.dart';

void main() {
  final generator = EventKeyGenerator();

  test('creates a 32-byte private seed and a 32-byte public key', () async {
    final keys = await generator.generate();

    expect(keys.privateSeed.length, 32);
    expect(keys.publicKey.length, 32);
  });

  test('creates a different key pair every time', () async {
    final first = await generator.generate();
    final second = await generator.generate();

    expect(first.publicKey, isNot(second.publicKey));
  });

  test('the public key verifies what the private seed signs', () async {
    final keys = await generator.generate();
    final algorithm = Ed25519();
    final message = utf8.encode('GP1.event-1.ticket-1');

    final keyPair = await algorithm.newKeyPairFromSeed(keys.privateSeed);
    final signature = await algorithm.sign(message, keyPair: keyPair);

    final isValid = await algorithm.verify(
      message,
      signature: Signature(
        signature.bytes,
        publicKey: SimplePublicKey(keys.publicKey, type: KeyPairType.ed25519),
      ),
    );
    expect(isValid, isTrue);
  });
}
