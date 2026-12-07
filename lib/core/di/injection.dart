import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gatepass/core/crypto/event_key_generator.dart';
import 'package:gatepass/core/crypto/key_store.dart';
import 'package:gatepass/core/database/app_database.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl.registerLazySingleton<AppDatabase>(
    () => AppDatabase(driftDatabase(name: 'gate_pass')),
  );

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  sl.registerLazySingleton<KeyStore>(
    () => KeyStore(sl<FlutterSecureStorage>()),
  );
  sl.registerLazySingleton<EventKeyGenerator>(EventKeyGenerator.new);
}
