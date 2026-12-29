import 'package:flutter_test/flutter_test.dart';
import 'package:school_finance_app/src/data/finance_repository.dart';
import 'package:school_finance_app/src/models/finance_models.dart';

void main() {
  test('investments add cash and refunds subtract cash', () async {
    final repository = FinanceRepository(
      accounts: const [
        SchoolAccount(
          id: 'cash',
          name: 'Cash',
          kind: 'Cash',
          balance: 1000,
          iconKey: 'cash',
        ),
      ],
      categories: const [
        FinanceCategory(
          id: 'investments',
          name: 'Investments',
          type: LedgerEntryType.investment,
          iconKey: 'growth',
        ),
        FinanceCategory(
          id: 'refunds',
          name: 'Refunds',
          type: LedgerEntryType.refund,
          iconKey: 'transfer',
        ),
      ],
      students: const [],
      gradeFeePlans: const [],
      budgets: const [],
      entries: const [],
      auditEvents: const [],
    );

    await repository.addEntry(
      type: LedgerEntryType.investment,
      accountId: 'cash',
      category: 'Investments',
      description: 'Capital contribution',
      amount: 500,
    );
    await repository.addEntry(
      type: LedgerEntryType.refund,
      accountId: 'cash',
      category: 'Refunds',
      description: 'Returned fee',
      amount: 100,
    );

    expect(repository.accounts.single.balance, 1400);
    expect(repository.monthlyInvestments, 500);
    expect(repository.monthlyRefunds, 100);
  });

  test('annual school fees use ten tuition months', () {
    const plan = GradeFeePlan(
      grade: 'Grade 1',
      monthlyTuition: 100,
      annualOtherFees: 50,
    );

    expect(plan.annualTotal, 1050);

    final repository = FinanceRepository(
      accounts: const [],
      categories: const [],
      students: [
        Student(
          id: 'ST-10',
          name: 'Ten Month Student',
          grade: 'Grade 1',
          monthlyTuition: 100,
        ),
      ],
      gradeFeePlans: const [plan],
      budgets: const [],
      entries: const [],
      auditEvents: const [],
    );

    expect(repository.totalFeesToCollect, 1000);
    expect(repository.tuitionDueForStudent('ST-10'), 1000);
    expect(repository.enrollmentRevenueForecast, 1000);
  });

  test('a partial term bills only the months selected in the form', () async {
    final repository = FinanceRepository(
      accounts: const [],
      categories: const [],
      students: const [],
      gradeFeePlans: const [],
      budgets: const [],
      entries: const [],
      auditEvents: const [],
    );
    await repository.addStudent(
      studentId: 'ST-PARTIAL',
      name: 'Partial Student',
      grade: 'Year 4',
      monthlyTuition: 100,
      guardianName: '',
      phone: '',
      feeStartMonth: 202606,
      feeEndMonth: 202606,
    );
    expect(repository.totalFeesToCollect, 100);
    expect(repository.tuitionDueForStudent('ST-PARTIAL'), 100);
    expect(repository.enrollmentRevenueForecast, 100);
  });

  test('imported tuition rows count toward student payment progress', () {
    final repository = FinanceRepository(
      accounts: const [],
      categories: const [],
      students: [
        Student(
          id: 'ST-IMPORT',
          name: 'Imported Student',
          grade: 'Grade 5',
          annualSchoolFee: 1000,
        ),
      ],
      gradeFeePlans: const [],
      budgets: const [],
      entries: [
        LedgerEntry(
          id: 'TX-IMPORT',
          type: LedgerEntryType.income,
          category: 'Tuition Fees',
          description: 'Imported tuition payment',
          amount: 400,
          accountId: 'cash',
          studentId: 'ST-IMPORT',
          createdBy: 'CSV Import',
          createdAt: DateTime(2026, 6, 1),
        ),
      ],
      auditEvents: const [],
    );

    expect(repository.tuitionPaidForStudent('ST-IMPORT'), 400);
    expect(repository.tuitionDueForStudent('ST-IMPORT'), 600);
    expect(repository.totalTuitionCollected, 400);
  });

  test('report entries only include categories the user can access', () async {
    final repository = FinanceRepository(
      accounts: const [],
      categories: const [
        FinanceCategory(
          id: 'salary',
          name: 'Salary',
          type: LedgerEntryType.expense,
          iconKey: 'salary',
        ),
        FinanceCategory(
          id: 'utilities',
          name: 'Utilities',
          type: LedgerEntryType.expense,
          iconKey: 'utility',
        ),
      ],
      students: const [],
      gradeFeePlans: const [],
      budgets: const [],
      entries: [
        LedgerEntry(
          id: 'salary-1',
          type: LedgerEntryType.expense,
          category: 'Salary',
          description: 'Teacher salary',
          amount: 1000,
          accountId: 'cash',
          createdBy: 'Admin',
          createdAt: DateTime(2026, 6, 1),
        ),
        LedgerEntry(
          id: 'utility-1',
          type: LedgerEntryType.expense,
          category: 'Utilities',
          description: 'Electricity bill',
          amount: 250,
          accountId: 'cash',
          createdBy: 'Admin',
          createdAt: DateTime(2026, 6, 1),
        ),
      ],
      auditEvents: const [],
    );

    await repository.updatePermissionProfile(
      repository
          .permissionProfileFor('accountant')
          .copyWith(
            allowedCategoryIds: {'utilities'},
            editableCategoryIds: {'utilities'},
          ),
    );

    repository.switchRole('accountant');
    expect(
      repository.reportEntriesForCurrentUser.map((entry) => entry.category),
      ['Utilities'],
    );
  });

  test('hostel fees are tracked separately and included in receivables', () {
    final repository = FinanceRepository(
      accounts: const [],
      categories: const [],
      students: [
        Student(
          id: 'ST-HOSTEL',
          name: 'Hostel Student',
          grade: 'Year 7',
          annualSchoolFee: 1000,
          isHostelResident: true,
          annualHostelFee: 500,
        ),
      ],
      gradeFeePlans: const [],
      budgets: const [],
      entries: [
        LedgerEntry(
          id: 'HOSTEL-1',
          type: LedgerEntryType.income,
          category: 'Hostel Fees',
          description: 'Quarterly hostel fee',
          amount: 150,
          accountId: 'cash',
          createdBy: 'Cashier',
          createdAt: DateTime(2026, 6, 1),
          tuitionDetails: TuitionDetails(
            studentName: 'Hostel Student',
            studentId: 'ST-HOSTEL',
            tuitionPerMonth: 50,
            paidMonths: [6, 7, 8],
            installmentType: TuitionInstallmentType.quarterly,
            feeType: StudentFeeType.hostel,
          ),
        ),
      ],
      auditEvents: const [],
    );

    expect(repository.totalFeesToCollect, 1500);
    expect(repository.tuitionPaidForStudent('ST-HOSTEL'), 0);
    expect(repository.hostelPaidForStudent('ST-HOSTEL'), 150);
    expect(repository.hostelDueForStudent('ST-HOSTEL'), 350);
  });

  test('tuition income is spread across the selected payment months', () async {
    final repository = FinanceRepository(
      accounts: const [
        SchoolAccount(
          id: 'cash',
          name: 'Cash',
          kind: 'Cash',
          balance: 0,
          iconKey: 'cash',
        ),
      ],
      categories: const [],
      students: const [],
      gradeFeePlans: const [],
      budgets: const [],
      entries: const [],
      auditEvents: const [],
    );

    await repository.addEntry(
      type: LedgerEntryType.income,
      accountId: 'cash',
      category: 'Tuition Fees',
      description: 'Quarterly tuition',
      amount: 300,
      tuitionDetails: const TuitionDetails(
        studentName: 'Student',
        studentId: 'ST-1',
        tuitionPerMonth: 100,
        paidMonths: [1, 2, 3],
        installmentType: TuitionInstallmentType.quarterly,
      ),
      transactionDate: DateTime(2026, 1, 10),
    );

    expect(repository.incomeForMonth(DateTime(2026, 1)), 100);
    expect(repository.incomeForMonth(DateTime(2026, 2)), 100);
    expect(repository.incomeForMonth(DateTime(2026, 3)), 100);
    expect(repository.incomeForMonth(DateTime(2026, 4)), 0);
  });

  test('tuition reports use selected months across years', () async {
    final repository = FinanceRepository(
      accounts: const [
        SchoolAccount(
          id: 'cash',
          name: 'Cash',
          kind: 'Cash',
          balance: 0,
          iconKey: 'cash',
        ),
      ],
      categories: const [],
      students: const [],
      gradeFeePlans: const [],
      budgets: const [],
      entries: const [],
      auditEvents: const [],
    );

    await repository.addEntry(
      type: LedgerEntryType.income,
      accountId: 'cash',
      category: 'Tuition Fees',
      description: 'Flexible tuition months',
      amount: 200,
      tuitionDetails: const TuitionDetails(
        studentName: 'Student',
        studentId: 'ST-1',
        tuitionPerMonth: 100,
        paidMonths: [202611, 202701],
      ),
      transactionDate: DateTime(2026, 11, 10),
    );

    expect(repository.incomeForMonth(DateTime(2026, 11)), 100);
    expect(repository.incomeForMonth(DateTime(2026, 12)), 0);
    expect(repository.incomeForMonth(DateTime(2027, 1)), 100);
    expect(
      repository.calculatedDueDate(
        repository.entries.single.tuitionDetails,
        paymentDate: DateTime(2026, 11, 10),
      ),
      DateTime(2027, 2, 1),
    );
  });

  test('tuition due date follows the final paid month', () {
    final repository = FinanceRepository.demo();
    const tuition = TuitionDetails(
      studentName: 'Student',
      studentId: 'ST-1',
      tuitionPerMonth: 100,
      paidMonths: [4, 5, 6],
      installmentType: TuitionInstallmentType.quarterly,
    );

    expect(
      repository.calculatedDueDate(tuition, paymentDate: DateTime(2026, 4, 12)),
      DateTime(2026, 7, 1),
    );
  });

  test(
    'a partial payment cannot recognise more revenue than was received',
    () async {
      final repository = FinanceRepository(
        accounts: const [
          SchoolAccount(
            id: 'cash',
            name: 'Cash',
            kind: 'Cash',
            balance: 0,
            iconKey: 'cash',
          ),
        ],
        categories: const [],
        students: const [],
        gradeFeePlans: const [],
        budgets: const [],
        entries: const [],
        auditEvents: const [],
      );

      await repository.addEntry(
        type: LedgerEntryType.income,
        accountId: 'cash',
        category: 'Tuition Fees',
        description: 'Discounted quarterly tuition',
        amount: 1200,
        transactionDate: DateTime(2026, 6, 12),
        tuitionDetails: const TuitionDetails(
          studentName: 'Discounted Student',
          studentId: 'ST-2',
          tuitionPerMonth: 1000,
          paidMonths: [6, 7, 8],
          installmentType: TuitionInstallmentType.quarterly,
          discountPercent: 60,
        ),
      );

      expect(repository.incomeForMonth(DateTime(2026, 6)), 1000);
      expect(repository.incomeForMonth(DateTime(2026, 7)), 200);
      expect(repository.incomeForMonth(DateTime(2026, 8)), 0);
      expect(repository.cashReceivedForMonth(DateTime(2026, 6)), 1200);
      expect(repository.nextFeeDueDateForStudent('ST-2'), DateTime(2026, 9, 1));
    },
  );

  test('tuition overpayment is placed in the final covered month', () async {
    final repository = FinanceRepository(
      accounts: const [
        SchoolAccount(
          id: 'cash',
          name: 'Cash',
          kind: 'Cash',
          balance: 0,
          iconKey: 'cash',
        ),
      ],
      categories: const [],
      students: const [],
      gradeFeePlans: const [],
      budgets: const [],
      entries: const [],
      auditEvents: const [],
    );

    await repository.addEntry(
      type: LedgerEntryType.income,
      accountId: 'cash',
      category: 'Tuition Fees',
      description: 'Flexible tuition payment',
      amount: 350,
      tuitionDetails: const TuitionDetails(
        studentName: 'Student',
        studentId: 'ST-1',
        tuitionPerMonth: 100,
        paidMonths: [6, 7, 8],
        installmentType: TuitionInstallmentType.quarterly,
      ),
      transactionDate: DateTime(2026, 6, 1),
    );

    expect(repository.incomeForMonth(DateTime(2026, 6)), 100);
    expect(repository.incomeForMonth(DateTime(2026, 7)), 100);
    expect(repository.incomeForMonth(DateTime(2026, 8)), 150);
    expect(repository.cashReceivedForMonth(DateTime(2026, 6)), 350);
  });

  test('general recurring income is spread over its covered months', () async {
    final repository = FinanceRepository(
      accounts: const [
        SchoolAccount(
          id: 'cash',
          name: 'Cash',
          kind: 'Cash',
          balance: 0,
          iconKey: 'cash',
        ),
      ],
      categories: const [],
      students: const [],
      gradeFeePlans: const [],
      budgets: const [],
      entries: const [],
      auditEvents: const [],
    );

    await repository.addEntry(
      type: LedgerEntryType.income,
      accountId: 'cash',
      category: 'Ferry Fees',
      description: 'Three months ferry fees',
      amount: 600,
      paymentFrequency: PaymentFrequency.recurring,
      recurringMonths: const [6, 7, 8],
    );

    final year = DateTime.now().year;
    expect(repository.incomeForMonth(DateTime(year, 6)), 200);
    expect(repository.incomeForMonth(DateTime(year, 7)), 200);
    expect(repository.incomeForMonth(DateTime(year, 8)), 200);
  });
}
