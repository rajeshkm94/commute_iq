import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../robots/app_robot.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final appRobot = AppRobot();

  testWidgets('Onboarding flow test', (WidgetTester tester) async {
    await appRobot.startApp(tester);
    await appRobot.completeOnboarding(tester);
    expect(appRobot.isOnboardingComplete(), isTrue);
  });
}