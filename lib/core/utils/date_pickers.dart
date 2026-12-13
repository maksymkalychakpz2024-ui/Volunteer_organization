import 'package:flutter/material.dart';

Future<DateTime?> pickDateTime(
  BuildContext context, {
  DateTime? initial,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final now = DateTime.now();
  final start = initial ?? now;
  final first = firstDate ?? DateTime(now.year - 1);
  final last = lastDate ?? DateTime(now.year + 3, 12, 31);

  final date = await showDatePicker(
    context: context,
    initialDate: start.isBefore(first)
        ? first
        : (start.isAfter(last) ? last : start),
    firstDate: first,
    lastDate: last,
    helpText: 'Оберіть дату',
    cancelText: 'Скасувати',
    confirmText: 'Далі',
  );
  if (date == null || !context.mounted) return null;

  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(start),
    helpText: 'Оберіть час',
    cancelText: 'Скасувати',
    confirmText: 'Готово',
  );
  if (time == null) return null;

  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
