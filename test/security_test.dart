import 'package:flutter_test/flutter_test.dart';
import 'package:school_finance_app/src/data/csv_import.dart';
import 'package:school_finance_app/src/data/finance_repository.dart';
import 'package:school_finance_app/src/models/finance_models.dart';

void main() {
  test(
    'auditor cannot mutate entries, students or administrator settings',
    () async {
      final repo = FinanceRepository.demo();
      final entry = repo.entries.first;
      final count = repo.entries.length;
      final balance = repo.totalBalance;
      repo.switchRole('auditor');
      await expectLater(
        repo.addEntry(
          type: LedgerEntryType.income,
          accountId: 'cash',
          category: 'Tuition Fees',
          description: 'Unauthorized',
          amount: 10,
        ),
        throwsStateError,
      );
      await expectLater(repo.deleteEntry(entry.id), throwsStateError);
      await expectLater(
        repo.addStudent(
          studentId: 'DEMO-NEW',
          name: 'Fictional',
          grade: 'Grade 4',
          monthlyTuition: 100,
          guardianName: '',
          phone: '',
        ),
        throwsStateError,
      );
      await expectLater(
        repo.updatePermissionProfile(
          repo.currentPermissionProfile.copyWith(
            permissions: {AppPermission.manageUsers},
          ),
        ),
        throwsStateError,
      );
      await expectLater(repo.backupSnapshot(), throwsStateError);
      repo.switchRole('admin');
      expect(repo.entries, hasLength(count));
      expect(repo.totalBalance, balance);
      expect(repo.students.any((s) => s.id == 'DEMO-NEW'), isFalse);
    },
  );

  test('cashier cannot post expenses or transfers', () async {
    final repo = FinanceRepository.demo()..switchRole('cashier');
    await expectLater(
      repo.addEntry(
        type: LedgerEntryType.expense,
        accountId: 'cash',
        category: 'Utilities',
        description: 'Unauthorized expense',
        amount: 10,
      ),
      throwsStateError,
    );
    await expectLater(
      repo.addEntry(
        type: LedgerEntryType.transfer,
        accountId: 'cash',
        targetAccountId: 'bank',
        category: 'Transfer',
        description: 'Unauthorized transfer',
        amount: 10,
      ),
      throwsStateError,
    );
    final count = repo.entries.length;
    await repo.addEntry(
      type: LedgerEntryType.income,
      accountId: 'cash',
      category: 'Tuition Fees',
      description: 'Allowed payment',
      amount: 10,
    );
    expect(repo.entries, hasLength(count + 1));
  });

  test(
    'permission profiles expose immutable sets; admin cannot be delegated',
    () async {
      final repo = FinanceRepository.demo();
      final cashier = repo.permissionProfileFor('cashier');
      expect(
        () => cashier.permissions.add(AppPermission.manageUsers),
        throwsUnsupportedError,
      );
      expect(
        () => cashier.allowedCategoryIds.add('power'),
        throwsUnsupportedError,
      );
      await expectLater(
        repo.updatePermissionProfile(
          cashier.copyWith(permissions: {AppPermission.manageUsers}),
        ),
        throwsStateError,
      );
      await expectLater(
        repo.updatePermissionProfile(
          repo.currentPermissionProfile.copyWith(permissions: {}),
        ),
        throwsStateError,
      );
      expect(repo.canExportFullBackup, isTrue);
      expect((await repo.backupSnapshot())['students'], isNotEmpty);
    },
  );

  test('restricted transactions cannot be edited or deleted by category-hidden roles', () async {
    final repo = FinanceRepository.demo();
    final hidden = repo.entries.firstWhere(
      (e) => e.type == LedgerEntryType.expense,
    );
    final profile = repo.permissionProfileFor('accountant');
    await repo.updatePermissionProfile(
      profile.copyWith(
        allowedCategoryIds: {'tuition'},
        editableCategoryIds: {'tuition'},
        permissions: {...profile.permissions, AppPermission.deleteEntries},
      ),
    );
    repo.switchRole('accountant');
    await expectLater(
      repo.updateEntry(
        entryId: hidden.id,
        type: LedgerEntryType.income,
        accountId: 'cash',
        category: 'Tuition Fees',
        description: 'Unauthorized change',
        amount: 10,
      ),
      throwsStateError,
    );
    await expectLater(repo.deleteEntry(hidden.id), throwsStateError);
  });

  test(
    'non-finite student fees, discounts and balances are rejected',
    () async {
      final repo = FinanceRepository.demo();
      for (final number in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        await expectLater(
          repo.addStudent(
            studentId: 'DEMO-NEW',
            name: 'Fictional',
            grade: 'Grade 4',
            monthlyTuition: number,
            guardianName: '',
            phone: '',
          ),
          throwsStateError,
        );
        await expectLater(
          repo.addAccount(
            name: 'Bad balance',
            kind: 'Cash',
            iconKey: 'cash',
            openingBalance: number,
          ),
          throwsStateError,
        );
        await expectLater(
          repo.addEntry(
            type: LedgerEntryType.income,
            accountId: 'cash',
            category: 'Tuition Fees',
            description: 'Invalid',
            amount: 10,
            monthlyAmount: number,
          ),
          throwsStateError,
        );
      }
      expect(repo.students.any((s) => s.id == 'DEMO-NEW'), isFalse);
    },
  );

  test('CSV parser rejects non-finite fields and oversized inputs', () {
    for (final number in ['NaN', 'Infinity', '-Infinity']) {
      expect(
        () => parseStudentCsv(
          studentCsvTemplate().replaceFirst('1200000', number),
        ),
        throwsA(isA<CsvImportException>()),
      );
      expect(
        () =>
            parseLedgerCsv(ledgerCsvTemplate().replaceFirst('1200000', number)),
        throwsA(isA<CsvImportException>()),
      );
      expect(
        () => parseStudentCsv(
          studentCsvTemplate().replaceFirst('1200000,0', '1200000,$number'),
        ),
        throwsA(isA<CsvImportException>()),
      );
    }
    expect(
      () => parseStudentCsv('x' * (maxCsvImportBytes + 1)),
      throwsA(isA<CsvImportException>()),
    );
    final lines = studentCsvTemplate().trimRight().split('\r\n');
    final oversized = [
      lines.first,
      ...List.filled(maxCsvImportRows + 1, lines.last),
    ].join('\r\n');
    expect(
      () => parseStudentCsv(oversized),
      throwsA(isA<CsvImportException>()),
    );
  });
}
