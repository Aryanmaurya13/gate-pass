import 'package:flutter_test/flutter_test.dart';
import 'package:gatepass/core/error/failure.dart';
import 'package:gatepass/core/error/result.dart';
import 'package:gatepass/features/events/domain/entities/event.dart';
import 'package:gatepass/features/events/domain/repositories/event_repository.dart';
import 'package:gatepass/features/events/domain/usecases/create_event.dart';

/// A hand-written fake: records what it was asked and always succeeds.
class FakeEventRepository implements EventRepository {
  String? savedName;

  @override
  Stream<List<Event>> watchEvents() => const Stream.empty();

  @override
  Future<Result<Event>> createEvent({
    required String name,
    required DateTime startsAt,
    required String venue,
  }) async {
    savedName = name;
    return Success(
      Event(
        id: 'id-1',
        name: name,
        startsAt: startsAt,
        venue: venue,
        publicKey: 'pk',
        createdAt: DateTime(2026, 12, 1),
      ),
    );
  }
}

void main() {
  late FakeEventRepository repository;
  late CreateEvent createEvent;

  setUp(() {
    repository = FakeEventRepository();
    // Pretend today is 10 Dec 2026, 3 pm, so tests never depend on the real date.
    createEvent = CreateEvent(
      repository,
      now: () => DateTime(2026, 12, 10, 15),
    );
  });

  Future<Result<Event>> run({
    String name = 'AKGEC Fest',
    String venue = 'Ghaziabad',
    DateTime? startsAt,
  }) {
    return createEvent(
      name: name,
      venue: venue,
      startsAt: startsAt ?? DateTime(2026, 12, 20),
    );
  }

  test('an empty name is rejected and nothing is saved', () async {
    final result = await run(name: '   ');

    expect(result, isA<Err<Event>>());
    expect((result as Err<Event>).failure, isA<ValidationFailure>());
    expect(repository.savedName, isNull);
  });

  test('an empty venue is rejected', () async {
    final result = await run(venue: '');

    expect(result, isA<Err<Event>>());
  });

  test('a date before today is rejected', () async {
    final result = await run(startsAt: DateTime(2026, 12, 9));

    expect(result, isA<Err<Event>>());
  });

  test('an event later today is allowed', () async {
    final result = await run(startsAt: DateTime(2026, 12, 10, 9));

    expect(result, isA<Success<Event>>());
  });

  test('a valid event is saved with a trimmed name', () async {
    final result = await run(name: '  AKGEC Fest  ');

    expect(result, isA<Success<Event>>());
    expect(repository.savedName, 'AKGEC Fest');
  });
}
