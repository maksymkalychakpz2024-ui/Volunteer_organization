import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volunteer_events_organizer/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('порожнє значення', () {
      expect(Validators.email(''), 'Введіть електронну пошту');
      expect(Validators.email(null), 'Введіть електронну пошту');
    });

    test('невірний формат', () {
      expect(Validators.email('user'), 'Невірний формат електронної пошти');
      expect(Validators.email('user@'), 'Невірний формат електронної пошти');
      expect(
        Validators.email('user@mail'),
        'Невірний формат електронної пошти',
      );
    });

    test('коректна адреса', () {
      expect(Validators.email('ivan.petrenko@example.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('порожній і короткий пароль', () {
      expect(Validators.password(''), 'Введіть пароль');
      expect(
        Validators.password('1234567'),
        'Пароль має містити щонайменше 8 символів',
      );
    });

    test('достатньо довгий пароль', () {
      expect(Validators.password('12345678'), isNull);
    });
  });

  group('Validators.firstName / lastName', () {
    test('обов\'язкові поля', () {
      expect(Validators.firstName(' '), "Введіть ім'я");
      expect(Validators.lastName(''), 'Введіть прізвище');
    });

    test('недопустимі символи', () {
      expect(Validators.firstName('Ivan1'), isNotNull);
    });

    test('коректні імена', () {
      expect(Validators.firstName('Іван'), isNull);
      expect(Validators.lastName("П'ятниця-Кравчук"), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('паролі не збігаються / збігаються', () {
      final controller = TextEditingController(text: 'password123');
      final validator = Validators.confirmPassword(controller);

      expect(validator(''), 'Підтвердіть пароль');
      expect(validator('other'), 'Паролі не збігаються');
      expect(validator('password123'), isNull);
    });
  });

  group('Validators.newPassword', () {
    test('має відрізнятися від поточного', () {
      expect(
        Validators.newPassword('password123', 'password123'),
        'Новий пароль має відрізнятися від поточного',
      );
      expect(Validators.newPassword('newpassword1', 'password123'), isNull);
    });
  });

  group('Validators.httpsUrl', () {
    test('перевірка посилання', () {
      expect(Validators.httpsUrl(''), 'Введіть посилання');
      expect(
        Validators.httpsUrl('http://example.com/a.png'),
        'Посилання має починатися з https://',
      );
      expect(Validators.httpsUrl('https://example.com/a.png'), isNull);
    });
  });
}
