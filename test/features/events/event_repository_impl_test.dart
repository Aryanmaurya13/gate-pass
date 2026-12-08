import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatepass/core/crypto/event_key_generator.dart';
import 'package:gatepass/core/crypto/key_store.dart';
import 'package:gatepass/core/database/app_database.dart';
import 'package:gatepass/core/error/result.dart';
import 'package:gatepass/features/events/data/repositories/event_repository_impl.dart';
import 'package:gatepass/features/events/domain/entities/event.dart';

void main() {
  late AppDatabase db;
  late KeyStore keyStore;
  late EventRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    FlutterSecureStorage.setMockInitialValues({});
    keyStore = KeyStore(const FlutterSecureStorage());
    repository = EventRepositoryImpl(
      db.eventsDao,
      keyStore,
      EventKeyGenerator(),
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<Event> createOne() async {
    final result = await repository.createEvent(
      name: 'AKGEC Fest',
      startsAt: DateTime(2026, 12, 20),
      venue: 'Ghaziabad',
    );
    return switch (result) {
      Success(:final value) => value,
      Err(:final failure) => fail('expected success, got ${failure.message}'),
    };
  }

  test('a created event appears in watchEvents', () async {
    final event = await createOne();

    final events = await repository.watchEvents().first;

    expect(events, [event]);
  });

  test('the private key is saved in the key store', () async {
    final event = await createOne();

    final seed = await keyStore.readPrivateKey(event.id);

    expect(seed, isNotNull);
    expect(seed!.length, 32);
  });

  test('the saved public key belongs to the saved private key', () async {
    final event = await createOne();
    final seed = await keyStore.readPrivateKey(event.id);

    final keyPair = await Ed25519().newKeyPairFromSeed(seed!);
    final publicKey = await keyPair.extractPublicKey();

    expect(base64Url.encode(publicKey.bytes), event.publicKey);
  });
}
