import 'package:equatable/equatable.dart';

class Event extends Equatable {
  const Event({
    required this.id,
    required this.name,
    required this.startsAt,
    required this.venue,
    required this.publicKey,
    required this.createdAt,
  });

  final String id;
  final String name;
  final DateTime startsAt;
  final String venue;

  final String publicKey;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, startsAt, venue, publicKey, createdAt];
}
