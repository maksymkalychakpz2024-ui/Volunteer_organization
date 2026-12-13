enum TaskPriority {
  high('Високий'),
  medium('Середній'),
  low('Низький');

  const TaskPriority(this.label);

  final String label;
}

enum TaskStatus {
  newTask('Нове'),
  inProgress('У роботі'),
  done('Виконано');

  const TaskStatus(this.label);

  final String label;

  TaskStatus get next => switch (this) {
    TaskStatus.newTask => TaskStatus.inProgress,
    TaskStatus.inProgress => TaskStatus.done,
    TaskStatus.done => TaskStatus.newTask,
  };
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.eventId,
    required this.title,
    required this.due,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.description = '',
    this.assigneeId,
  });

  final String id;
  final String eventId;
  final String title;
  final String description;
  final DateTime due;
  final TaskPriority priority;
  final TaskStatus status;
  final String? assigneeId;
  final DateTime createdAt;

  bool get isDone => status == TaskStatus.done;

  TaskItem copyWith({
    String? title,
    String? description,
    DateTime? due,
    TaskPriority? priority,
    TaskStatus? status,
    String? assigneeId,
    bool clearAssignee = false,
  }) {
    return TaskItem(
      id: id,
      eventId: eventId,
      title: title ?? this.title,
      description: description ?? this.description,
      due: due ?? this.due,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'eventId': eventId,
    'title': title,
    'description': description,
    'due': due.toIso8601String(),
    'priority': priority.name,
    'status': status.name,
    'assigneeId': assigneeId,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String,
      eventId: json['eventId'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      due: DateTime.parse(json['due'] as String),
      priority: TaskPriority.values.byName(json['priority'] as String),
      status: TaskStatus.values.byName(json['status'] as String),
      assigneeId: json['assigneeId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class TaskDraft {
  const TaskDraft({
    required this.eventId,
    required this.title,
    required this.description,
    required this.due,
    required this.priority,
    this.id,
  });

  final String? id;
  final String eventId;
  final String title;
  final String description;
  final DateTime due;
  final TaskPriority priority;
}
