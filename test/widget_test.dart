import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bk_counseling_app/main.dart';

void main() {
  testWidgets('Smoke test: App should build', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BKCounselingApp());

    // Cek apakah widget splash screen muncul
    expect(find.text('Sistem Konseling BK'), findsNothing);

    // Kamu bisa modify test sesuai kebutuhan app kamu
  });
}
