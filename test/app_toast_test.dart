import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/shared/widgets/app_toast.dart';

/// Pumps a bare Scaffold, fires a toast into it, and returns the SnackBar rect.
Future<Rect> _showToast(WidgetTester tester, Size logicalSize) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = logicalSize;
  addTearDown(tester.view.reset);

  late BuildContext ctx;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );

  AppToast.show(ctx, title: 'Login failed', description: 'Please try again.');
  await tester.pump(); // kick off the entrance animation
  await tester.pump(const Duration(milliseconds: 800)); // let it settle

  // The SnackBar element itself fills the width; the visible card is the
  // Material inside it, after the margin has been applied.
  return tester.getRect(
    find
        .descendant(of: find.byType(SnackBar), matching: find.byType(Material))
        .first,
  );
}

void main() {
  group('AppToast placement', () {
    testWidgets('anchors bottom-right and caps its width on a wide screen',
        (tester) async {
      const screen = Size(1400, 1000);
      final rect = await _showToast(tester, screen);

      // Capped, not stretched edge to edge.
      expect(rect.width, lessThanOrEqualTo(420.0 + 0.5));

      // Hugging the right edge at the standard inset.
      expect(screen.width - rect.right, closeTo(16, 0.5));

      // Well past the midpoint — i.e. actually right-aligned, not centred.
      expect(rect.left, greaterThan(screen.width / 2));

      // Sitting on the bottom.
      expect(screen.height - rect.bottom, closeTo(16, 0.5));
    });

    testWidgets('spans the width on a phone, still bottom-inset',
        (tester) async {
      const screen = Size(390, 844);
      final rect = await _showToast(tester, screen);

      // Too narrow to cap, so it fills between the two insets.
      expect(rect.left, closeTo(16, 0.5));
      expect(screen.width - rect.right, closeTo(16, 0.5));
      expect(screen.height - rect.bottom, closeTo(16, 0.5));
    });
  });
}
