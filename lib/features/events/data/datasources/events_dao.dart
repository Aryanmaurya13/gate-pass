import 'package:drift/drift.dart';
import 'package:gatepass/core/database/app_database.dart';
import 'package:gatepass/core/database/tables/events_table.dart';

part 'events_dao.g.dart';

@DriftAccessor(tables: [Events])
class EventsDao extends DatabaseAccessor<AppDatabase> with _$EventsDaoMixin {
  EventsDao(super.attachedDatabase);

  Stream<List<EventRow>> watchAll() {
    final query = select(events)
      ..orderBy([(t) => OrderingTerm.asc(t.startsAt)]);
    return query.watch();
  }

  Future<void> insertEvent(EventsCompanion event) {
    return into(events).insert(event);
  }
}
