class AuthException implements Exception {
  const AuthException(this.code, this.message);

  final String code;

  final String message;

  bool get requiresRecentLogin => code == 'requires-recent-login';

  factory AuthException.fromCode(String code) {
    final message = switch (code) {
      'invalid-email' => 'Невірний формат електронної пошти',
      'user-disabled' => 'Цей обліковий запис вимкнено',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' ||
      'invalid-login-credentials' =>
        'Не вдалося увійти. Перевірте email і пароль',
      'email-already-in-use' => 'Цей email уже зареєстровано. Спробуйте увійти',
      'weak-password' =>
        'Пароль занадто слабкий. Використайте щонайменше 8 символів',
      'too-many-requests' => 'Забагато спроб. Спробуйте пізніше',
      'network-request-failed' =>
        'Немає з’єднання з інтернетом. Перевірте мережу',
      'popup-closed-by-user' ||
      'cancelled-popup-request' => 'Вхід через Google скасовано',
      'popup-blocked' => 'Браузер заблокував вікно входу Google. Дозвольте спливаючі вікна для цього сайту',
      'account-exists-with-different-credential' =>
        'Цей email уже зареєстровано іншим способом. Увійдіть за email і паролем '
            'та підключіть Google у профілі',
      'credential-already-in-use' =>
        'Цей обліковий запис Google уже підключено до іншого користувача',
      'provider-already-linked' =>
        'Google уже підключено до вашого облікового запису',
      'unauthorized-domain' =>
        'Цей домен не дозволено в налаштуваннях Firebase Authentication',
      'requires-recent-login' =>
        'Для цієї дії потрібно повторно увійти в обліковий запис',
      'operation-not-allowed' =>
        'Вхід за email і паролем вимкнено в налаштуваннях Firebase',
      _ => 'Сталася помилка. Спробуйте ще раз',
    };
    return AuthException(code, message);
  }

  @override
  String toString() => 'AuthException($code): $message';
}
