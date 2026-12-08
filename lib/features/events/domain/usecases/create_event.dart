import 'package:gatepass/core/error/failure.dart';
import 'package:gatepass/core/error/result.dart';
import 'package:gatepass/features/events/domain/entities/event.dart';
import 'package:gatepass/features/events/domain/repositories/event_repository.dart';

class CreateEvent {
  CreateEvent(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final EventRepository _repository;
  final DateTime Function() _now;

  Future<Result<Event>> call({
    required String name,
    required DateTime startsAt,
    required String venue,
  }) async {
    final cleanName = name.trim();
    final cleanVenue = venue.trim();

    if (cleanName.isEmpty) {
      return const Err(ValidationFailure('Please enter the event name'));
    }
    if (cleanVenue.isEmpty) {
      return const Err(ValidationFailure('Please enter the venue'));
    }
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    if (startsAt.isBefore(today)) {
      return const Err(ValidationFailure('The event date is in the past'));
    }

    return _repository.createEvent(
      name: cleanName,
      startsAt: startsAt,
      venue: cleanVenue,
    );
  }
}
