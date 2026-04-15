import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

import "package:playbondhu/core/theme/app_theme.dart";

void main() {
  testWidgets("Dark theme builds without errors", (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
