// Drives the app on an emulator in CI and saves screenshots of the main
// screens. Run with:
// flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_screens_test.dart
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cybertrack12/main.dart' as app;
// ignore: deprecated_member_use -- material_ui migration waits until youtube_player_iframe and speech_to_text move too (see AUTOPILOT.md)
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> settle(WidgetTester tester, [int seconds = 2]) async {
  // Web views and progress spinners never fully settle, so pump for a while.
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  if (f.evaluate().isEmpty) return;
  await tester.tap(f.first);
  await settle(tester);
}

final _shots = <String, String>{};

/// Captures the Flutter layer tree directly (no platform plugin needed).
/// Embedded web views (the YouTube player) appear blank in these images.
Future<void> shot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer;
    if (layer is! OffsetLayer) return;
    final ratio = math.min(view.flutterView.devicePixelRatio, 2.0);
    final image = await layer.toImage(Offset.zero & view.size, pixelRatio: ratio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data != null) _shots[name] = base64Encode(data.buffer.asUint8List());
  });
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture main screens', (tester) async {
    app.main();
    await settle(tester, 5);

    final onLogin = find.text('Get started').evaluate().isNotEmpty ||
        find.text('Continue without an account').evaluate().isNotEmpty;
    if (onLogin) {
      await shot(tester, '01-welcome');
      await tapText(tester, 'Get started');
      await tapText(tester, 'Continue without an account');
      await settle(tester, 3);
    }
    await shot(tester, '02-home');

    await tapText(tester, 'Study');
    await shot(tester, '03-study');

    await tapText(tester, 'CTF');
    await shot(tester, '06-study-ctf');

    await tapText(tester, 'Plan');
    await shot(tester, '07-plan');

    await tapText(tester, 'Track');
    await shot(tester, '08-track');

    // Lesson page last: its YouTube web view is heavy on the CI emulator.
    await tapText(tester, 'Study');
    await tapText(tester, 'DSA');
    binding.reportData = {'screenshots': _shots};
    await tapText(tester, 'Arrays and hash maps');
    await settle(tester, 3);
    final quizTab = find.widgetWithText(Tab, 'Quiz');
    if (quizTab.evaluate().isNotEmpty) {
      await tester.tap(quizTab);
      await settle(tester);
      await shot(tester, '09-lesson-quiz');
    }
    binding.reportData = {'screenshots': _shots};
  });
}
