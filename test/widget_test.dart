
import 'package:flutter_test/flutter_test.dart';
import 'package:food_diary/main.dart';

void main() {
  testWidgets(
    'FoodDiary splash and navigation test',
    (WidgetTester tester) async {
      await tester.pumpWidget(const FoodDiaryApp());

      // Verify Splash Screen
      expect(find.text('FoodDiary'), findsOneWidget);

      // Wait for 2-second Splash Screen
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Verify Login Page
      expect(find.text('Welcome Back!'), findsOneWidget);

      expect(find.text('Email Address'), findsOneWidget);

      expect(find.text('Login'), findsOneWidget);
    },
  );
}
