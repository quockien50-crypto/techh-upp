import 'package:flutter/material.dart';
import 'package:app_client/main.dart';
import 'package:app_client/screens/login_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('UI & Widget Tests', () {
    testWidgets('MainApp launches and shows LoginScreen when unauthenticated', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MainApp());
      await tester.pumpAndSettle();

      expect(find.text('TechUp Fleet'), findsOneWidget);
      expect(find.text('ĐĂNG NHẬP'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('LoginScreen shows mock credentials chip and allows tap to fill', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: LoginScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('TechUp Fleet'), findsOneWidget);
      expect(find.textContaining('taixe@vhu.vn'), findsWidgets);

      // Tap mock credentials banner chip
      final mockChip = find.textContaining('Tài khoản thử nghiệm');
      expect(mockChip, findsOneWidget);
      await tester.tap(mockChip);
      await tester.pump();

      final emailFinder = find.widgetWithText(TextFormField, 'Email hoặc Tên đăng nhập');
      expect(emailFinder, findsOneWidget);
    });
  });
}
