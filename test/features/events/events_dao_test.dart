import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatepass/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  EventsCompanion event(String id, DateTime startsAt) {
    return EventsCompanion.insert(
      id: id,
      name: 'Event $id',
      startsAt: startsAt,
      venue: 'Noida',
      publicKey: 'pk-$id',
      createdAt: DateTime(2026, 11, 1),
    );
  }

  test('watchAll returns events sorted by start date', () async {
    await db.eventsDao.insertEvent(event('later', DateTime(2026, 12, 20)));
    await db.eventsDao.insertEvent(event('sooner', DateTime(2026, 12, 5)));

    final rows = await db.eventsDao.watchAll().first;

    expect(rows.map((r) => r.id).toList(), ['sooner', 'later']);
  });

  test('watchAll emits again when a new event is added', () async {
    final lengths = <int>[];
    final sub = db.eventsDao.watchAll().listen((rows) {
      lengths.add(rows.length);
    });

    await pumpEventQueue(); // first query runs: no events yet
    await db.eventsDao.insertEvent(event('a', DateTime(2026, 12, 5)));
    await pumpEventQueue(); // the stream runs the query again

    expect(lengths, [0, 1]);
    await sub.cancel();
  });
}
