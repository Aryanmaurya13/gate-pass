import 'dart:convert';

import 'package:gatepass/core/crypto/event_key_generator.dart';
import 'package:gatepass/core/crypto/key_store.dart';
import 'package:gatepass/core/database/app_database.dart';
import 'package:gatepass/core/error/failure.dart';
import 'package:gatepass/core/error/result.dart';
import 'package:gatepass/features/events/data/datasources/events_dao.dart';
import 'package:gatepass/features/events/domain/entities/event.dart';
import 'package:gatepass/features/events/domain/repositories/event_repository.dart';
import 'package:uuid/uuid.dart';

class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this._dao, this._keyStore, this._keyGenerator);

  final EventsDao _dao;
  final KeyStore _keyStore;
  final EventKeyGenerator _keyGenerator;
  final _uuid = const Uuid();

  @override
  Stream<List<Event>> watchEvents() {
    return _dao.watchAll().map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Future<Result<Event>> createEvent({
    required String name,
    required DateTime startsAt,
    required String venue,
  }) async {
    final id = _uuid.v4();
    try {
      final keys = await _keyGenerator.generate();
      await _keyStore.savePrivateKey(id, keys.privateSeed);

      // Drift stores dates in whole seconds. Drop the milliseconds now,
      // so the event we return is exactly the one that gets saved.
      final now = DateTime.now();
      final createdAt = now.subtract(
        Duration(milliseconds: now.millisecond, microseconds: now.microsecond),
      );

      final event = Event(
        id: id,
        name: name,
        startsAt: startsAt,
        venue: venue,
        publicKey: base64Url.encode(keys.publicKey),
        createdAt: createdAt,
      );
      await _dao.insertEvent(
        EventsCompanion.insert(
          id: event.id,
          name: event.name,
          startsAt: event.startsAt,
          venue: event.venue,
          publicKey: event.publicKey,
          createdAt: event.createdAt,
        ),
      );
      return Success(event);
    } on Exception {
      // Don't leave a private key behind for an event that was never saved.
      await _keyStore.deletePrivateKey(id);
      return const Err(DatabaseFailure('Could not create the event'));
    }
  }

  Event _toEntity(EventRow row) {
    return Event(
      id: row.id,
      name: row.name,
      startsAt: row.startsAt,
      venue: row.venue,
      publicKey: row.publicKey,
      createdAt: row.createdAt,
    );
  }
}
