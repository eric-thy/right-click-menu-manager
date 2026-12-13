import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:right_click_menu_manager/widgets/app_select.dart';

void main() {
  testWidgets('channel switch stays inline and reverses without resizing', (
    tester,
  ) async {
    var channel = 'stable';
    int changes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) => AppSegmentedSelect<String>(
                value: channel,
                options: const {'stable': '正式版', 'preview': '预览版'},
                onChanged: (newValue) => setState(() {
                  changes++;
                  channel = newValue;
                }),
              ),
            ),
          ),
        ),
      ),
    );
    final control = find.byType(AppSegmentedSelect<String>);
    final stable = find.text('Stable');
    final preview = find.text('Preview');
    final thumb = find.descendant(
      of: control,
      matching: find.byType(FractionallySizedBox),
    );
    final width = tester.getSize(control).width;
    final start = tester.getCenter(thumb).dx;
    expect(start, tester.getCenter(stable).dx);
    await tester.tap(stable);
    expect(changes, 0);
    await tester.tap(preview);
    await tester.pump();
    expect(channel, 'preview');
    await tester.pump(const Duration(milliseconds: 75));
    expect(
      tester.getCenter(thumb).dx,
      inExclusiveRange(start, tester.getCenter(preview).dx),
    );
    await tester.tap(stable);
    await tester.pumpAndSettle();
    expect(tester.getCenter(thumb).dx, start);
    await tester.tap(preview);
    await tester.pumpAndSettle();
    expect(changes, 3);
    expect(tester.getCenter(thumb).dx, tester.getCenter(preview).dx);
    expect(tester.getSize(control).width, width);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
  });
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('$kind follows the pointer and commits only on release', (
      tester,
    ) async {
      var value = 'system';
      final changes = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (context, update) => AppSegmentedSelect<String>(
                  value: value,
                  options: const {
                    'system': '跟随系统',
                    'light': '浅色',
                    'dark': '深色',
                  },
                  onChanged: (v) => update(() {
                    value = v;
                    changes.add(v);
                  }),
                ),
              ),
            ),
          ),
        ),
      );
      final thumb = find.byType(FractionallySizedBox);
      final origin = tester.getCenter(thumb);
      final step = tester.getSize(thumb).width;
      final grab = origin + Offset(step * .2, 0);
      var drag = await tester.startGesture(grab, kind: kind);
      // Keep the initial grip offset, including after reversing at a boundary.
      for (final fraction in [.45, 1.3, 2.5, -.6, .25, 1.75]) {
        await drag.moveTo(grab + Offset(step * fraction, 0));
        await tester.pump();
        expect(
          tester.getCenter(thumb).dx,
          closeTo(origin.dx + step * fraction.clamp(0, 2), .001),
        );
        expect(changes, isEmpty);
      }
      await drag.up();
      await tester.pumpAndSettle();
      expect(changes, ['dark']);
      expect(tester.getCenter(thumb).dx, closeTo(origin.dx + 2 * step, .001));

      drag = await tester.startGesture(tester.getCenter(thumb), kind: kind);
      await drag.moveBy(Offset(-1.3 * step, 0));
      await tester.pump();
      await drag.cancel();
      await tester.pumpAndSettle();
      expect(changes, ['dark']);
      expect(tester.getCenter(thumb).dx, closeTo(origin.dx + 2 * step, .001));

      await tester.drag(thumb, Offset(-.86 * step, 0), kind: kind);
      await tester.pumpAndSettle();
      expect(changes, ['dark', 'light']);
      expect(tester.getCenter(thumb).dx, closeTo(origin.dx + step, .001));
      await tester.drag(thumb, Offset(.34 * step, 0), kind: kind);
      await tester.pumpAndSettle();
      expect(changes, ['dark', 'light']);
      expect(tester.getCenter(thumb).dx, closeTo(origin.dx + step, .001));
    });
  }
}
