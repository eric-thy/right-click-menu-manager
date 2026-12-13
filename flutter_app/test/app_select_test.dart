import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:right_click_menu_manager/widgets/app_select.dart';

void main() {
  testWidgets(
    'select keeps trailing arrow fixed and closes on choice or Escape',
    (tester) async {
      var selected = 'a';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (context, refresh) => AppSelect<String>(
                  value: selected,
                  options: [
                    AppSelectOption(value: 'a', label: 'Short'),
                    AppSelectOption(value: 'b', label: 'Longer label'),
                  ],
                  onChanged: (v) => refresh(() => selected = v),
                ),
              ),
            ),
          ),
        ),
      );
      final control = find.byType(AppSelect<String>);
      final arrow = find.byIcon(Icons.expand_more_rounded);
      final bounds = tester.getRect(control);
      final right = tester.getRect(arrow).right;
      expect(bounds.right - right, closeTo(9, .01));
      await tester.tap(control);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Longer label'));
      await tester.pumpAndSettle();
      expect(selected, 'b');
      expect(tester.getRect(control), bounds);
      expect(tester.getRect(arrow).right, right);
      await tester.tap(arrow);
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemButton), findsNWidgets(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemButton), findsNothing);
      expect(selected, 'b');
    },
  );
}
