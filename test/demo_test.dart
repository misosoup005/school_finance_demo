import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_finance_app/src/data/finance_repository.dart';
import 'package:school_finance_app/src/models/finance_models.dart';

void main() {
  test('the starting balances reconcile with the sample ledger', () {
    for (final month in [1, 6, 12]) {
      final demo = FinanceRepository.demo(today: DateTime(2026, month, 1));
      expect(demo.students, hasLength(12));
      expect(demo.students.every((s) => s.id.startsWith('DEMO-')), isTrue);
      expect(demo.entries.map((e) => e.id).toSet().length, demo.entries.length);
      expect(demo.entries.every((e) => e.receipts.isEmpty), isTrue);
      final net = demo.entries.fold<double>(
        0,
        (balance, entry) =>
            balance +
            switch (entry.type) {
              LedgerEntryType.income ||
              LedgerEntryType.investment => entry.amount,
              LedgerEntryType.refund ||
              LedgerEntryType.expense => -entry.amount,
              LedgerEntryType.transfer => 0,
            },
      );
      expect(demo.totalBalance, net);
      expect(demo.nextFeeDueDateForStudent('DEMO-001'), isNull);
      expect(
        demo.nextFeeDueDateForStudent('DEMO-002'),
        DateTime(2026, month + 1),
      );
      expect(demo.hostelDueForStudent('DEMO-001'), 120000);
      expect(demo.tuitionDueForStudent('DEMO-001'), 0);
    }
  });

  test('editing and deleting a transfer reverses both sides', () async {
    final demo = FinanceRepository.demo();
    final initial = demo.totalBalance;
    final cash = demo.accounts.first.balance;
    await demo.addEntry(
      type: LedgerEntryType.transfer,
      accountId: 'cash',
      targetAccountId: 'bank',
      category: 'Transfer',
      description: 'Cash deposit',
      amount: 500,
    );
    final id = demo.entries.first.id;
    expect(demo.accounts.first.balance, cash - 500);
    await demo.updateEntry(
      entryId: id,
      type: LedgerEntryType.transfer,
      accountId: 'cash',
      targetAccountId: 'bank',
      category: 'Transfer',
      description: 'Cash deposit',
      amount: 300,
    );
    expect(demo.accounts.first.balance, cash - 300);
    expect(demo.totalBalance, initial);
    await demo.deleteEntry(id);
    expect(demo.totalBalance, initial);
    expect(demo.accounts.first.balance, cash);
    expect(demo.auditEvents.first.action, 'Deleted transaction');
  });

  test(
    'an invalid transfer leaves the ledger and balances untouched',
    () async {
      final demo = FinanceRepository.demo();
      final before = jsonEncode(
        (await demo.backupSnapshot())..remove('generated_at'),
      );
      await expectLater(
        demo.addEntry(
          type: LedgerEntryType.transfer,
          accountId: 'cash',
          targetAccountId: 'cash',
          category: 'Transfer',
          description: 'Invalid',
          amount: 50,
        ),
        throwsStateError,
      );
      expect(
        jsonEncode((await demo.backupSnapshot())..remove('generated_at')),
        before,
      );
    },
  );

  test('a cashier sees income categories and an auditor cannot post', () {
    final demo = FinanceRepository.demo()..switchRole('cashier');
    expect(demo.can(AppPermission.createEntries), isTrue);
    expect(
      demo.categoriesForCurrentUser().every(
        (c) => c.type == LedgerEntryType.income,
      ),
      isTrue,
    );
    expect(demo.entries.any((e) => e.type == LedgerEntryType.expense), isFalse);
    demo.switchRole('auditor');
    expect(demo.can(AppPermission.createEntries), isFalse);
    expect(demo.can(AppPermission.audit), isTrue);
  });
}
