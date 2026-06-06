import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_game_chinese/screens/auth_screen.dart';

void main() {
  testWidgets('Auth screen shows login form', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AuthScreen()),
    );

    expect(find.text('CHINESE PRO'), findsOneWidget);
    expect(find.text('Đăng Nhập'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Mật khẩu'), findsOneWidget);
  });
}
