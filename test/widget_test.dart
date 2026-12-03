import 'package:flutter_test/flutter_test.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart';
import 'package:sabsudhrega_frontend/features/splash/presentation/splash_screen.dart';
import 'package:sabsudhrega_frontend/main.dart';

void main() {
  testWidgets('Branded splash transitions to account entry', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.byType(SignupView), findsOneWidget);
  });
}
