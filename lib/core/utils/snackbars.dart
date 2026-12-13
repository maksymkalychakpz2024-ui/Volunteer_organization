import 'package:flutter/material.dart';

void showInfoSnackBar(BuildContext context, String message) {
  showMessengerSnackBar(ScaffoldMessenger.of(context), message);
}

void showMessengerSnackBar(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        width: 400,
      ),
    );
}

void showComingSoon(BuildContext context) {
  showInfoSnackBar(
    context,
    'Цю функцію буде реалізовано в наступній лабораторній роботі',
  );
}
