enum ParticipantRole {
  organizer('Організатор'),
  volunteer('Волонтер');

  const ParticipantRole(this.label);

  final String label;
}

enum ParticipantStatus {
  invited('Запрошено'),
  confirmed('Підтверджено'),
  declined('Відхилено');

  const ParticipantStatus(this.label);

  final String label;
}

class Participant {
  const Participant({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.addedAt,
  });

  final String id;
  final String eventId;
  final String userId;
  final String name;
  final String email;
  final ParticipantRole role;
  final ParticipantStatus status;
  final DateTime addedAt;

  bool get isOrganizer => role == ParticipantRole.organizer;
  bool get isConfirmed => status == ParticipantStatus.confirmed;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  Participant copyWith({ParticipantStatus? status}) {
    return Participant(
      id: id,
      eventId: eventId,
      userId: userId,
      name: name,
      email: email,
      role: role,
      status: status ?? this.status,
      addedAt: addedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'eventId': eventId,
    'userId': userId,
    'name': name,
    'email': email,
    'role': role.name,
    'status': status.name,
    'addedAt': addedAt.toIso8601String(),
  };

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] as String,
      eventId: json['eventId'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: ParticipantRole.values.byName(json['role'] as String),
      status: ParticipantStatus.values.byName(json['status'] as String),
      addedAt: DateTime.parse(json['addedAt'] as String),
    );
  }
}
