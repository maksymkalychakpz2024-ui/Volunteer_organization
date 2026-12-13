const List<String> _monthsShort = [
  'січ',
  'лют',
  'бер',
  'квіт',
  'трав',
  'черв',
  'лип',
  'серп',
  'вер',
  'жов',
  'лист',
  'груд',
];

const List<String> _monthsGenitive = [
  'січня',
  'лютого',
  'березня',
  'квітня',
  'травня',
  'червня',
  'липня',
  'серпня',
  'вересня',
  'жовтня',
  'листопада',
  'грудня',
];

String _two(int value) => value.toString().padLeft(2, '0');

/// «10:00»
String formatTime(DateTime date) => '${_two(date.hour)}:${_two(date.minute)}';

/// «12.10.2026»
String formatDate(DateTime date) =>
    '${_two(date.day)}.${_two(date.month)}.${date.year}';

/// «12.10.2026, 10:00»
String formatDateTime(DateTime date) =>
    '${formatDate(date)}, ${formatTime(date)}';

String monthShort(DateTime date) => _monthsShort[date.month - 1];

String formatDayMonth(DateTime date) => '${date.day} ${monthShort(date)}';

String formatLongDateTime(DateTime date) =>
    '${date.day} ${_monthsGenitive[date.month - 1]}, ${formatTime(date)}';

String formatDue(DateTime date) => 'до ${formatDayMonth(date)}';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
