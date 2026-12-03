import 'package:drift/drift.dart';
import 'package:gatepass/core/database/tables/events_table.dart';
import 'package:gatepass/features/events/data/datasources/events_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Events], daos: [EventsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}
