import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volunteer_events_organizer/app/app.dart';

void main() {
  testWidgets('Запуск відкриває екран входу, а «Увійти» — головний екран',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const VolunteerApp());
    await tester.pumpAndSettle();

    expect(find.text('Вхід'), findsOneWidget);

    await tester.tap(find.text('Увійти'));
    await tester.pumpAndSettle();

    expect(find.text('Вітаємо, Іване!'), findsOneWidget);
  });
}
