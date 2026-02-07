import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'robots/app_robot.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final appRobot = AppRobot();

  testWidgets('End-to-end test for the app', (WidgetTester tester) async {
    await appRobot.launchApp(tester);
    await appRobot.performOnboarding(tester);
    await appRobot.verifyHomeScreen(tester);
  });
}