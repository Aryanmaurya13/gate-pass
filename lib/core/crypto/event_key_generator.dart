import 'package:cryptography/cryptography.dart';

class EventKeys {
  const EventKeys({required this.privateSeed, required this.publicKey});
  final List<int> privateSeed;
  final List<int> publicKey;
}

class EventKeyGenerator {
  final _algorithm = Ed25519();

  Future<EventKeys> generate() async {
    final keyPair = await _algorithm.newKeyPair();
    final privateSeed = await keyPair.extractPrivateKeyBytes();
    final publicKey = await keyPair.extractPublicKey();

    return EventKeys(privateSeed: privateSeed, publicKey: publicKey.bytes);
  }
}
