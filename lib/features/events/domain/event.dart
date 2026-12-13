enum EventStatus {
  planned('Заплановано'),
  ongoing('Триває'),
  finished('Завершено'),
  cancelled('Скасовано');

  const EventStatus(this.label);

  final String label;

  bool get isActive => this == planned || this == ongoing;
}

class VolunteerEvent {
  const VolunteerEvent({
    required this.id,
    required this.title,
    required this.place,
    required this.start,
    required this.end,
    required this.organizerId,
    required this.createdAt,
    this.description = '',
    this.maxParticipants,
    this.status = EventStatus.planned,
    this.coverUrl,
  });

  final String id;
  final String title;
  final String description;
  final String place;
  final DateTime start;
  final DateTime end;
  final int? maxParticipants;
  final EventStatus status;
  final String organizerId;
  final DateTime createdAt;

  final String? coverUrl;

  VolunteerEvent copyWith({
    String? title,
    String? description,
    String? place,
    DateTime? start,
    DateTime? end,
    int? maxParticipants,
    bool clearMaxParticipants = false,
    EventStatus? status,
    String? coverUrl,
    bool clearCoverUrl = false,
  }) {
    return VolunteerEvent(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      place: place ?? this.place,
      start: start ?? this.start,
      end: end ?? this.end,
      maxParticipants: clearMaxParticipants
          ? null
          : (maxParticipants ?? this.maxParticipants),
      status: status ?? this.status,
      organizerId: organizerId,
      createdAt: createdAt,
      coverUrl: clearCoverUrl ? null : (coverUrl ?? this.coverUrl),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'place': place,
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'maxParticipants': maxParticipants,
    'status': status.name,
    'organizerId': organizerId,
    'createdAt': createdAt.toIso8601String(),
    'coverUrl': coverUrl,
  };

  factory VolunteerEvent.fromJson(Map<String, dynamic> json) {
    return VolunteerEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      place: json['place'] as String,
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      maxParticipants: json['maxParticipants'] as int?,
      status: EventStatus.values.byName(json['status'] as String),
      organizerId: json['organizerId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      coverUrl: json['coverUrl'] as String?,
    );
  }
}

class EventDraft {
  const EventDraft({
    required this.title,
    required this.description,
    required this.place,
    required this.start,
    required this.end,
    this.maxParticipants,
    this.status = EventStatus.planned,
    this.coverUrl,
  });

  final String title;
  final String description;
  final String place;
  final DateTime start;
  final DateTime end;
  final int? maxParticipants;
  final EventStatus status;
  final String? coverUrl;
}
