import 'package:gatepass/features/events/domain/entities/event.dart';
import 'package:gatepass/features/events/domain/repositories/event_repository.dart';

class WatchEvents {
  WatchEvents(this._repository);

  final EventRepository _repository;

  Stream<List<Event>> call() => _repository.watchEvents();
}
