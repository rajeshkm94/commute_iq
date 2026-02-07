class AppRobot {
  final WidgetTester tester;

  AppRobot(this.tester);

  Future<void> tapOn(String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> enterText(String key, String text) async {
    await tester.enterText(find.byKey(ValueKey(key)), text);
    await tester.pumpAndSettle();
  }

  Future<void> verifyText(String key, String expectedText) async {
    expect(find.byKey(ValueKey(key)), findsOneWidget);
    expect((find.byKey(ValueKey(key)).evaluate().single.widget as Text).data, expectedText);
  }
}