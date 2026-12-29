part of 'finance_repository.dart';

const _accounts = [
  SchoolAccount(
    id: 'cash',
    name: 'Main Cash Box',
    kind: 'Cash',
    balance: 0,
    iconKey: 'cash',
  ),
  SchoolAccount(
    id: 'bank',
    name: 'Operating Account',
    kind: 'Bank',
    balance: 0,
    iconKey: 'bank',
  ),
];

const _categories = [
  FinanceCategory(
    id: 'tuition',
    name: 'Tuition Fees',
    type: LedgerEntryType.income,
    iconKey: 'tuition',
  ),
  FinanceCategory(
    id: 'hostel',
    name: 'Hostel Fees',
    type: LedgerEntryType.income,
    iconKey: 'hostel',
  ),
  FinanceCategory(
    id: 'clubs',
    name: 'School Clubs',
    type: LedgerEntryType.income,
    iconKey: 'activity',
  ),
  FinanceCategory(
    id: 'materials',
    name: 'Classroom Supplies',
    type: LedgerEntryType.expense,
    iconKey: 'supplies',
  ),
  FinanceCategory(
    id: 'power',
    name: 'Utilities',
    type: LedgerEntryType.expense,
    iconKey: 'utility',
  ),
  FinanceCategory(
    id: 'transport',
    name: 'Transport',
    type: LedgerEntryType.expense,
    iconKey: 'school_bus',
  ),
  FinanceCategory(
    id: 'investment',
    name: 'Investments',
    type: LedgerEntryType.investment,
    iconKey: 'growth',
  ),
  FinanceCategory(
    id: 'refund',
    name: 'Refunds',
    type: LedgerEntryType.refund,
    iconKey: 'receipt',
  ),
];

const _plans = [
  GradeFeePlan(grade: 'Grade 4', monthlyTuition: 85000),
  GradeFeePlan(grade: 'Grade 5', monthlyTuition: 95000),
  GradeFeePlan(grade: 'Grade 6', monthlyTuition: 105000),
];

const _names = [
  'Mira Meadow',
  'Sol Fern',
  'Lumi Vale',
  'Koa Reed',
  'Tavi Birch',
  'Uma Lake',
  'Ari Willow',
  'Niko Glen',
  'Rin Maple',
  'Pia Bloom',
  'Leo Moss',
  'Zia Pine',
];

// Open halfway through a ten-month term, regardless of when the demo runs.
FinanceRepository _buildDemo(DateTime today) {
  DateTime month(int offset) => DateTime(today.year, today.month + offset);
  final students = <Student>[];
  final entries = <LedgerEntry>[];

  void record(
    int offset,
    LedgerEntryType type,
    String category,
    String description,
    double amount, {
    String account = 'bank',
    String? target,
    TuitionDetails? tuition,
  }) {
    final period = month(offset);
    final days = offset == 0 ? today.day : 28;
    final day = type == LedgerEntryType.transfer
        ? today.day
        : 1 + (entries.length * 5 + 3) % days;
    final date = DateTime(
      period.year,
      period.month,
      day,
      9 + entries.length % 7,
      entries.length % 60,
    );
    entries.add(
      LedgerEntry(
        id: 'DEMO-TX-${entries.length + 1}',
        type: type,
        accountId: account,
        targetAccountId: target,
        category: category,
        description: description,
        amount: amount,
        createdBy: 'Demo Bursar',
        createdAt: date,
        studentId: tuition?.studentId,
        tuitionDetails: tuition,
        paymentFrequency: tuition == null
            ? PaymentFrequency.oneTime
            : PaymentFrequency.recurring,
        recurringMonths: tuition?.paidMonths ?? const [],
        monthlyAmount: tuition?.tuitionPerMonth,
      ),
    );
  }

  for (var i = 0; i < _names.length; i++) {
    final plan = _plans[i % _plans.length];
    final resident = i % 4 == 0;
    final student = Student(
      id: 'DEMO-${(i + 1).toString().padLeft(3, '0')}',
      name: _names[i],
      grade: plan.grade,
      monthlyTuition: plan.monthlyTuition,
      academicYear: month(-5).year == month(4).year
          ? '${today.year}'
          : '${month(-5).year}-${month(4).year}',
      feeStartMonth: feeMonthKey(month(-5)),
      feeEndMonth: feeMonthKey(month(4)),
      enrollmentDate: month(-5),
      nextDueDate: month(-5),
      isHostelResident: resident,
      annualHostelFee: resident ? 300000 : 0,
      discountPercent: i % 3 == 0 ? 10 : 0,
      attendanceType: i == 7
          ? StudentAttendanceType.partTime
          : StudentAttendanceType.fullDay,
    );
    students.add(student);

    // Prepaid, current, late and unpaid examples make the filters useful.
    final monthsPaid = [10, 6, 3, 5, 6, 0][i % 6];
    for (var paid = 0; paid < monthsPaid;) {
      final count = monthsPaid == 10 ? 5 : 1;
      final offset = paid - 5;
      final details = TuitionDetails(
        studentId: student.id,
        studentName: student.name,
        tuitionPerMonth: student.monthlyTuition,
        discountPercent: student.discountPercent,
        paidMonths: [
          for (var j = 0; j < count; j++) feeMonthKey(month(offset + j)),
        ],
      );
      record(
        offset,
        LedgerEntryType.income,
        'Tuition Fees',
        'Tuition · ${student.name}',
        details.payableAmount,
        tuition: details,
      );
      paid += count;
    }
    if (resident) {
      final details = TuitionDetails(
        feeType: StudentFeeType.hostel,
        studentId: student.id,
        studentName: student.name,
        tuitionPerMonth: 30000,
        paidMonths: [for (var j = -5; j <= 0; j++) feeMonthKey(month(j))],
      );
      record(
        -5,
        LedgerEntryType.income,
        'Hostel Fees',
        'Boarding · ${student.name}',
        details.payableAmount,
        tuition: details,
      );
    }
  }

  for (var i = -5; i <= 0; i++) {
    record(
      i,
      LedgerEntryType.expense,
      'Utilities',
      'Electricity and water',
      114000 + 3500.0 * i,
    );
    record(i, LedgerEntryType.expense, 'Transport', 'Bus service', 165000);
    record(
      i,
      LedgerEntryType.income,
      'School Clubs',
      'Robotics club dues',
      72000 + 2000.0 * i,
      account: 'cash',
    );
    record(
      i,
      LedgerEntryType.expense,
      'Classroom Supplies',
      'Sketchbooks and pencils',
      42500 + 1000.0 * i,
      account: 'cash',
    );
  }
  record(
    -2,
    LedgerEntryType.investment,
    'Investments',
    'Lab equipment grant',
    450000,
  );
  record(
    0,
    LedgerEntryType.refund,
    'Refunds',
    'Cancelled club trip',
    18000,
    account: 'cash',
  );
  record(
    0,
    LedgerEntryType.transfer,
    'Transfer',
    'Petty cash top-up',
    100000,
    target: 'cash',
  );

  entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final repository = FinanceRepository(
    accounts: _accounts,
    categories: _categories,
    students: students,
    gradeFeePlans: _plans,
    budgets: const [
      BudgetPlan(category: 'Transport', monthlyAmount: 180000),
      BudgetPlan(category: 'Classroom Supplies', monthlyAmount: 40000),
      BudgetPlan(category: 'Utilities', monthlyAmount: 120000),
    ],
    entries: entries,
    auditEvents: [
      for (final entry in entries)
        AuditEvent(
          id: 'AUD-${entry.id}',
          actor: entry.createdBy,
          action: 'Created ${entry.type.name}',
          detail: entry.description,
          createdAt: entry.createdAt,
        ),
    ],
  );
  for (final entry in entries) {
    repository._applyEntry(entry);
  }
  return repository;
}
