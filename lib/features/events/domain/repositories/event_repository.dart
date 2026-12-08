import 'package:gatepass/core/error/result.dart';
import 'package:gatepass/features/events/domain/entities/event.dart';

abstract interface class EventRepository {
  Stream<List<Event>> watchEvents();

  Future<Result<Event>> createEvent({
    required String name,
    required DateTime startsAt,
    required String venue,
  });
}
