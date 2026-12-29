import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_finance_app/src/app.dart';
import 'package:school_finance_app/src/features/home_shell.dart';

Future<void> openPortal(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const SchoolFinanceApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the dashboard opens directly and offers a read-only role', (
    tester,
  ) async {
    await openPortal(tester, const Size(1440, 960));
    expect(find.text('Alderwick Academy'), findsOneWidget);
    expect(find.text('New Entry'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch demo role'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demo Auditor'));
    await tester.pumpAndSettle();
    expect(find.text('Demo Auditor'), findsOneWidget);
    expect(find.text('New Entry'), findsNothing);
    expect(find.text('Permissions'), findsNothing);
    expect(find.text('Audit'), findsOneWidget);
  });

  testWidgets('a new cash deposit appears in the ledger and audit trail', (
    tester,
  ) async {
    await openPortal(tester, const Size(1440, 960));
    await tester.tap(find.text('New Entry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    for (final input in {
      'Description': 'Club deposit',
      'Amount paid': '2,000',
    }.entries) {
      final field = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == input.key,
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, input.value);
    }
    await tester.tap(find.text('Record'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryDialog), findsNothing);
    await tester.tap(find.text('Ledger'));
    await tester.pumpAndSettle();
    expect(find.text('Club deposit'), findsOneWidget);
    await tester.tap(find.text('Club deposit'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Entry Details'), findsOneWidget);
    await tester.tap(find.text('Audit'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Club deposit'), findsWidgets);
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('navigation and student search at width $width', (
      tester,
    ) async {
      await openPortal(tester, Size(width, 900));
      final navigation = find.byType(
        width < 900 ? MobileGlassNav : DesktopSidebar,
      );
      Future<void> go(String label, Type page) async {
        await tester.tap(
          find.descendant(of: navigation, matching: find.text(label)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(page), findsOneWidget);
      }

      await go('Ledger', TransactionsPage);
      expect(find.textContaining('Petty cash top-up'), findsWidgets);
      await go('Reports', ReportsPage);
      await go('Students', StudentsPage);
      await tester.enterText(find.byType(TextField).first, 'DEMO-003');
      await tester.pumpAndSettle();
      expect(find.text('Lumi Vale'), findsOneWidget);
      await go('Setup', SetupPage);
      await go(width < 900 ? 'Perms' : 'Permissions', PermissionsPage);
      await go('Audit', AuditPage);
    });
  }
}
