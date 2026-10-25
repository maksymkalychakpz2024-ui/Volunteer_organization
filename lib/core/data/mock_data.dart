enum TaskPriority { high, medium, low }

enum TaskStatus { newTask, inProgress, done }

class MockUser {
  const MockUser({
    required this.firstName,
    required this.greetingName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.roleLabel,
  });

  final String firstName;

  final String greetingName;
  final String lastName;
  final String email;
  final String phone;
  final String roleLabel;

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName[0]}${lastName[0]}';
}

class MockEvent {
  const MockEvent({
    required this.day,
    required this.month,
    required this.title,
    required this.place,
    required this.time,
    required this.status,
  });

  final String day;
  final String month;
  final String title;
  final String place;
  final String time;
  final String status;
}

class MockTask {
  const MockTask({
    required this.title,
    required this.eventTitle,
    required this.due,
    required this.priority,
    required this.status,
  });

  final String title;
  final String eventTitle;
  final String due;
  final TaskPriority priority;
  final TaskStatus status;
}

abstract final class MockData {
  static const MockUser user = MockUser(
    firstName: 'Іван',
    greetingName: 'Іване',
    lastName: 'Петренко',
    email: 'ivan.petrenko@example.com',
    phone: '+380 67 123 45 67',
    roleLabel: 'Волонтер',
  );

  static const List<MockEvent> upcomingEvents = [
    MockEvent(
      day: '12',
      month: 'жов',
      title: 'Прибирання міського парку',
      place: 'Парк Стрийський',
      time: '10:00',
      status: 'Заплановано',
    ),
    MockEvent(
      day: '14',
      month: 'жов',
      title: 'Збір допомоги для притулку',
      place: 'Площа Ринок',
      time: '14:00',
      status: 'Заплановано',
    ),
    MockEvent(
      day: '18',
      month: 'жов',
      title: 'Благодійний ярмарок',
      place: 'Арсенал',
      time: '12:00',
      status: 'Заплановано',
    ),
  ];

  static const List<MockTask> myTasks = [
    MockTask(
      title: 'Зібрати контейнери для сміття',
      eventTitle: 'Прибирання міського парку',
      due: 'до 11 жов',
      priority: TaskPriority.high,
      status: TaskStatus.newTask,
    ),
    MockTask(
      title: 'Підготувати оголошення',
      eventTitle: 'Благодійний ярмарок',
      due: 'до 15 жов',
      priority: TaskPriority.medium,
      status: TaskStatus.newTask,
    ),
    MockTask(
      title: 'Домовитися про транспорт',
      eventTitle: 'Збір допомоги для притулку',
      due: 'до 13 жов',
      priority: TaskPriority.high,
      status: TaskStatus.newTask,
    ),
    MockTask(
      title: 'Закупити рукавиці та мішки',
      eventTitle: 'Прибирання міського парку',
      due: 'до 12 жов',
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
    ),
    MockTask(
      title: 'Скласти схему зон прибирання',
      eventTitle: 'Прибирання міського парку',
      due: 'до 14 жов',
      priority: TaskPriority.low,
      status: TaskStatus.inProgress,
    ),
  ];

  static const int organizedEventsCount = 4;
  static const int participantEventsCount = 3;
  static int get activeTasksCount => myTasks.length;
}
