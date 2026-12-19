import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_list_app/modules/splash/views/splash_view.dart';

void main() {
  testWidgets('splash title stays visible and centered on mobile widths', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 430.0, 600.0]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      await tester.pumpWidget(const MaterialApp(home: SplashView()));
      await tester.pump(const Duration(milliseconds: 450));

      final title = find.text('Daily Task');
      expect(title, findsOneWidget);
      expect(tester.getCenter(title).dx, closeTo(width / 2, 1));
      expect(find.text('TaskFlow'), findsNothing);
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
