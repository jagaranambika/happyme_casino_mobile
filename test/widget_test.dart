import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zuwa_casino_app/app.dart';

void main() {
  testWidgets('app boots into a MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ZuwaCasinoApp()));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
