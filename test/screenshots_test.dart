// Writes 390×844 screenshots of every screen to docs/screenshots/.
//
// flutter test --dart-define=SCREENSHOTS=true test/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/data/demo_practice_backend.dart';
import 'package:hello_world/main.dart';
import 'package:hello_world/widgets/floating_nav_bar.dart';
import 'package:material_ui/material_ui.dart';

const enabled = bool.fromEnvironment('SCREENSHOTS');
const ratio = 2.0;
const logical = Size(390, 844);

DateTime clock() => DateTime(2026, 12, 16, 10, 40);

Future<void> shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final image = await tester.runAsync(
    () => layer.toImage(Offset.zero & (logical * ratio)),
  );
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  final file = File('docs/screenshots/$name.png')..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

Finder nav(String label) => find.descendant(
      of: find.byType(FloatingNavBar),
      matching: find.text(label),
    );

void main() {
  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    final t = theme.name;
    testWidgets('screenshots ($t)', skip: !enabled, (tester) async {
      tester.view.physicalSize = logical * ratio;
      tester.view.devicePixelRatio = ratio;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        PracticeApp(
          clock: clock,
          themeMode: theme,
          backend: DemoPracticeBackend(clock: clock),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      await tester.runAsync(() async {});
      final view = tester.binding.renderViews.first;
      final splash = await tester.runAsync(
        () => (view.debugLayer! as OffsetLayer)
            .toImage(Offset.zero & (logical * ratio)),
      );
      final splashBytes = await tester.runAsync(
        () => splash!.toByteData(format: ui.ImageByteFormat.png),
      );
      File('docs/screenshots/01_splash_$t.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(splashBytes!.buffer.asUint8List());

      await tester.pumpAndSettle();
      await tester.tap(find.text('2'));
      await tester.tap(find.text('4'));
      await tester.pump();
      await shot(tester, '02_sign_in_$t');
      await tester.tap(find.text('Use demo PIN'));
      await tester.pump(const Duration(seconds: 1));
      await shot(tester, '03_today_$t');

      await tester.drag(find.byType(ListView).first, const Offset(0, -560));
      await shot(tester, '04_today_timeline_$t');

      await tester.tap(nav('Schedule'));
      await shot(tester, '05_schedule_day_$t');
      await tester.tap(find.text('Week'));
      await shot(tester, '06_schedule_week_$t');

      await tester.tap(nav('Patients'));
      await shot(tester, '07_patients_$t');

      await tester.enterText(find.byType(TextField), 'Priya');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.tap(find.text('Priya Sharma'));
      await shot(tester, '08_profile_overview_$t');
      await tester.tap(find.widgetWithText(Tab, 'Visits'));
      await shot(tester, '09_profile_visits_$t');
      await tester.tap(find.widgetWithText(Tab, 'Services'));
      await shot(tester, '10_profile_services_$t');
      await tester.tap(find.widgetWithText(Tab, 'Payments'));
      await shot(tester, '11_profile_payments_$t');
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(nav('Today'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('NEXT PATIENT'));
      await shot(tester, '12_appointment_$t');
      await tester.tap(find.text('Check in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start visit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Complete visit'));
      await shot(tester, '13_record_payment_$t');
      await tester.tap(find.textContaining('Record ₹'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.runAsync(() async {});
      final success = await tester.runAsync(
        () => (view.debugLayer! as OffsetLayer)
            .toImage(Offset.zero & (logical * ratio)),
      );
      final successBytes = await tester.runAsync(
        () => success!.toByteData(format: ui.ImageByteFormat.png),
      );
      File('docs/screenshots/14_payment_recorded_$t.png')
          .writeAsBytesSync(successBytes!.buffer.asUint8List());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.tap(nav('Payments'));
      await shot(tester, '15_payments_$t');
      await tester.drag(find.byType(ListView).first, const Offset(0, -620));
      await shot(tester, '16_payments_dues_$t');

      await tester.tap(nav('More'));
      await shot(tester, '17_more_$t');

      await tester.tap(nav('Today'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add appointment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Patient'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aarav Mehta').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ChoiceChip).at(1));
      await shot(tester, '18_add_appointment_$t');
    });
  }
}
