// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_desk_mobile/main.dart';

void main() {
  group('Тесты экрана авторизации (LoginScreen)', () {
    testWidgets('Отрисовка заголовка, полей ввода и кнопки входа', (WidgetTester tester) async {
      // Запускаем приложение
      await tester.pumpWidget(const ServiceDeskApp());

      // Проверяем заголовок AppBar
      expect(find.text('Система учёта оборудования'), findsOneWidget);

      // Проверяем наличие полей "Логин" и "Пароль"
      expect(find.widgetWithText(TextField, 'Логин'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Пароль'), findsOneWidget);

      // Проверяем наличие кнопки "Войти"
      expect(find.widgetWithText(FilledButton, 'Войти'), findsOneWidget);
    });

    testWidgets('Ввод логина/пароля и отображение SnackBar при ошибке соединения', (WidgetTester tester) async {
      await tester.pumpWidget(const ServiceDeskApp());

      // Находим поля ввода
      final loginField = find.widgetWithText(TextField, 'Логин');
      final passwordField = find.widgetWithText(TextField, 'Пароль');
      final submitButton = find.widgetWithText(FilledButton, 'Войти');

      // Вводим тестовые данные
      await tester.enterText(loginField, 'admin');
      await tester.enterText(passwordField, '123456');
      await tester.pump();

      // Проверяем, что текст корректно ввелся в поля
      expect(find.text('admin'), findsOneWidget);
      expect(find.text('123456'), findsOneWidget);

      // Нажимаем на кнопку "Войти"
      await tester.tap(submitButton);

      // Ждем завершения асинхронного запроса Api.login и анимации появления SnackBar
      await tester.pumpAndSettle();

      // Так как реальный бэкенд в среде тестов заблокирован (HTTP 400/ошибка сети),
      // Api.login выбросит исключение, и должен появиться SnackBar с текстом "Ошибка: ..."
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Ошибка:'), findsOneWidget);
    });
  });
}
