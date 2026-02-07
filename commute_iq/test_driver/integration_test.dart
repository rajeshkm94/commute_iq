import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('Integration Test', () {
    final FlutterDriver driver = FlutterDriver.connect();

    tearDownAll(() async {
      await driver.close();
    });

    test('App launches and displays onboarding', () async {
      await driver.waitFor(find.byType('OnboardingScreen'));
      expect(await driver.getText(find.byValueKey('onboarding_title')), 'Welcome');
    });

    test('Complete onboarding flow', () async {
      await driver.tap(find.byValueKey('next_button'));
      await driver.waitFor(find.byType('HomeScreen'));
      expect(await driver.getText(find.byValueKey('home_title')), 'Home');
    });
  });
}