import 'package:flutter/widgets.dart';

abstract final class Validators {
  static final RegExp _emailRegExp = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final RegExp _nameRegExp = RegExp(r"^[\p{L}'’\- ]+$", unicode: true);

  static String? _personName(String? value, String emptyMessage) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return emptyMessage;
    if (text.length < 2) return 'Мінімум 2 символи';
    if (!_nameRegExp.hasMatch(text)) {
      return 'Лише літери, пробіл, апостроф і дефіс';
    }
    return null;
  }

  static String? firstName(String? value) => _personName(value, "Введіть ім'я");

  static String? lastName(String? value) =>
      _personName(value, 'Введіть прізвище');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Введіть електронну пошту';
    if (!_emailRegExp.hasMatch(text))
      return 'Невірний формат електронної пошти';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль';
    if (value.length < 8) return 'Пароль має містити щонайменше 8 символів';
    return null;
  }

  static String? requiredPassword(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль';
    return null;
  }

  static FormFieldValidator<String> confirmPassword(
    TextEditingController original,
  ) {
    return (value) {
      if (value == null || value.isEmpty) return 'Підтвердіть пароль';
      if (value != original.text) return 'Паролі не збігаються';
      return null;
    };
  }

  static String? newPassword(String? value, String currentPassword) {
    final error = password(value);
    if (error != null) return error;
    if (value == currentPassword) {
      return 'Новий пароль має відрізнятися від поточного';
    }
    return null;
  }

  static String? httpsUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Введіть посилання';
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Посилання має починатися з https://';
    }
    return null;
  }
}
