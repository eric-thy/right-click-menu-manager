import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:right_click_menu_manager/app_state.dart';
import 'package:right_click_menu_manager/models.dart';
import 'package:right_click_menu_manager/widgets/sidebar.dart';
import 'package:right_click_menu_manager/pages/dashboard_page.dart';

void main() {
  testWidgets(
    'toggle, all destinations and shield stay on one axis, even on reversal',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = AppState();
      addTearDown(state.dispose);
      bool collapsed = true;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Row(
                children: [
                  AppSidebar(
                    state: state,
                    collapsed: collapsed,
                    onToggle: () => setState(() => collapsed = !collapsed),
                    onSelect: state.selectSection,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final toggle = find.byKey(const ValueKey('sidebar-toggle'));
      final sidebar = find.byType(AppSidebar);
      final center = tester.getCenter(sidebar).dx;
      void checkAxis() {
        expect(tester.takeException(), isNull);
        expect(tester.getCenter(toggle).dx, center);
        for (final icon in [
          Icons.shield_outlined,
          ...sectionSpecs.values.map((s) => s.icon),
        ]) {
          expect(tester.getCenter(find.byIcon(icon)).dx, center);
        }
      }

      checkAxis();
      final width = tester.getSize(sidebar).width;
      for (int i = 0; i < 3; i++) {
        await tester.tap(toggle);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 135));
        checkAxis();
        expect(tester.getSize(sidebar).width, greaterThan(width));
      }
      await tester.pumpAndSettle();
      checkAxis();
      expect(find.text('Dashboard'), findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.getSize(sidebar).width, width);
      checkAxis();
      await tester.tap(find.byIcon(Icons.folder_outlined));
      expect(state.section, NavSection.folders);
    },
  );

  testWidgets('dashboard links open the advertised subset', (tester) async {
    tester.view.physicalSize = const Size(844, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = AppState()
      ..scan = ScanData.fromJson({
        'entries': [
          {'id': 'a', 'enabled': true},
          {'id': 'b', 'enabled': false},
        ],
      })
      ..search = 'no match'
      ..filter = EntryFilter.disabled;
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DashboardPage(state: state)),
      ),
    );
    await tester.tap(find.text('Enabled'));
    expect(state.visibleEntries.single.id, 'a');
    await tester.tap(find.text('Disabled'));
    expect(state.visibleEntries.single.id, 'b');
    await tester.tap(find.text('All items'));
    expect(state.visibleEntries.length, 2);
  });
}
