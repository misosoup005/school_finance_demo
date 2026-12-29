import 'package:flutter/foundation.dart';

import '../models/finance_models.dart';

part 'demo_data.dart';

const defaultStaffAccounts = <StaffAccount>[
  StaffAccount(
    username: 'admin',
    displayName: 'Demo Administrator',
    role: 'Administrator',
  ),
  StaffAccount(
    username: 'principal',
    displayName: 'Demo Principal',
    role: 'Principal',
  ),
  StaffAccount(username: 'bursar', displayName: 'Demo Bursar', role: 'Bursar'),
  StaffAccount(
    username: 'accountant',
    displayName: 'Demo Accountant',
    role: 'Accountant',
  ),
  StaffAccount(
    username: 'cashier',
    displayName: 'Demo Cashier',
    role: 'Cashier',
  ),
  StaffAccount(
    username: 'registrar',
    displayName: 'Demo Registrar',
    role: 'Registrar',
  ),
  StaffAccount(
    username: 'auditor',
    displayName: 'Demo Auditor',
    role: 'Auditor',
  ),
];

class FinanceRepository extends ChangeNotifier {
  FinanceRepository({
    required List<SchoolAccount> accounts,
    required List<FinanceCategory> categories,
    required List<Student> students,
    required List<GradeFeePlan> gradeFeePlans,
    required List<BudgetPlan> budgets,
    required List<LedgerEntry> entries,
    required List<AuditEvent> auditEvents,
  }) : _accounts = List.of(accounts),
       _staffAccounts = List.of(defaultStaffAccounts),
       _categories = List.of(categories),
       _students = List.of(students),
       _gradeFeePlans = List.of(gradeFeePlans),
       _budgets = List.of(budgets),
       _entries = List.of(entries),
       _auditEvents = List.of(auditEvents),
       _permissionProfiles = _defaultPermissionProfiles(categories);

  factory FinanceRepository.demo({DateTime? today}) =>
      _buildDemo(today ?? DateTime.now());

  int _nextEntryId = 1;

  String _newEntryId() {
    String id;
    do {
      id = 'TX-${_nextEntryId++}';
    } while (_entries.any((entry) => entry.id == id));
    return id;
  }

  static Map<String, UserPermissionProfile> _defaultPermissionProfiles(
    List<FinanceCategory> categories,
  ) {
    final allCategoryIds = categories.map((category) => category.id).toSet();
    final incomeCategoryIds = categories
        .where((category) => category.type == LedgerEntryType.income)
        .map((category) => category.id)
        .toSet();
    final setupPermissions = {
      AppPermission.dashboard,
      AppPermission.ledger,
      AppPermission.reports,
      AppPermission.students,
      AppPermission.setup,
      AppPermission.audit,
      AppPermission.createEntries,
      AppPermission.editEntries,
      AppPermission.deleteEntries,
      AppPermission.manageStudents,
      AppPermission.manageAccounts,
      AppPermission.manageCategories,
      AppPermission.manageUsers,
    };
    final officePermissions = {
      AppPermission.dashboard,
      AppPermission.ledger,
      AppPermission.reports,
      AppPermission.students,
      AppPermission.manageStudents,
      AppPermission.createEntries,
      AppPermission.editEntries,
    };
    final readOnlyPermissions = {
      AppPermission.dashboard,
      AppPermission.ledger,
      AppPermission.reports,
      AppPermission.audit,
    };
    return {
      for (final account in defaultStaffAccounts)
        account.username: UserPermissionProfile(
          username: account.username,
          displayName: account.displayName,
          role: account.role,
          permissions: switch (account.username) {
            'admin' => setupPermissions,
            'principal' => {
              ...officePermissions,
              AppPermission.setup,
              AppPermission.audit,
              AppPermission.manageCategories,
            },
            'bursar' || 'accountant' => {
              ...officePermissions,
              AppPermission.audit,
              AppPermission.manageAccounts,
              AppPermission.manageCategories,
            },
            'cashier' => {
              AppPermission.dashboard,
              AppPermission.ledger,
              AppPermission.students,
              AppPermission.createEntries,
            },
            'registrar' => {
              AppPermission.dashboard,
              AppPermission.students,
              AppPermission.manageStudents,
              AppPermission.createEntries,
            },
            'auditor' => readOnlyPermissions,
            _ => readOnlyPermissions,
          },
          allowedCategoryIds:
              account.username == 'cashier' || account.username == 'registrar'
              ? incomeCategoryIds
              : allCategoryIds,
          editableCategoryIds: {
            if (account.username == 'admin' ||
                account.username == 'bursar' ||
                account.username == 'accountant' ||
                account.username == 'principal')
              ...allCategoryIds,
          },
        ),
    };
  }

  final List<SchoolAccount> _accounts;
  final List<StaffAccount> _staffAccounts;
  final List<FinanceCategory> _categories;
  final List<Student> _students;
  final List<GradeFeePlan> _gradeFeePlans;
  final List<BudgetPlan> _budgets;
  final List<LedgerEntry> _entries;
  final List<AuditEvent> _auditEvents;
  final Map<String, UserPermissionProfile> _permissionProfiles;
  List<SchoolAccount> get accounts => List.unmodifiable(_accounts);
  List<StaffAccount> get staffAccounts => List.unmodifiable(_staffAccounts);
  List<FinanceCategory> get categories => List.unmodifiable(_categories);
  List<Student> get students => List.unmodifiable(_students);
  List<GradeFeePlan> get gradeFeePlans => List.unmodifiable(_gradeFeePlans);
  List<BudgetPlan> get budgets => List.unmodifiable(_budgets);
  List<LedgerEntry> get entries => List.unmodifiable(_visibleEntries);

  List<LedgerEntry> get reportEntriesForCurrentUser => entries;
  List<AuditEvent> get auditEvents => List.unmodifiable(_auditEvents);
  List<UserPermissionProfile> get permissionProfiles => _staffAccounts
      .map((account) => permissionProfileFor(account.username))
      .toList(growable: false);

  String _currentUsername = 'admin';
  String get currentUsername => _currentUsername;
  String get currentUser => currentPermissionProfile.displayName;
  UserPermissionProfile get currentPermissionProfile =>
      permissionProfileFor(_currentUsername);

  void switchRole(String username) {
    if (!_permissionProfiles.containsKey(username)) {
      throw ArgumentError.value(username, 'username', 'Unknown demo role');
    }
    _currentUsername = username;
    notifyListeners();
  }

  bool get isAdmin => currentPermissionProfile.isAdmin;
  double collectionTarget = 85;

  UserPermissionProfile permissionProfileFor(String username) {
    final exact = _permissionProfiles[username];
    if (exact != null) return _immutableProfile(exact);
    final normalized = username.toLowerCase();
    for (final entry in _permissionProfiles.entries) {
      if (entry.key.toLowerCase() == normalized) {
        return _immutableProfile(entry.value);
      }
    }
    throw StateError('Unknown demo role.');
  }

  UserPermissionProfile _immutableProfile(UserPermissionProfile profile) =>
      profile.copyWith(
        permissions: Set.unmodifiable(profile.permissions),
        allowedCategoryIds: Set.unmodifiable(profile.allowedCategoryIds),
        editableCategoryIds: Set.unmodifiable(profile.editableCategoryIds),
      );

  bool get canExportFullBackup => isAdmin;

  void _requirePermission(AppPermission permission) {
    if (!can(permission)) {
      throw StateError('This demo role cannot perform this action.');
    }
  }

  void _requireAdmin() {
    if (!isAdmin) {
      throw StateError('Only the demo administrator can perform this action.');
    }
  }

  bool canPostEntryType(LedgerEntryType type) {
    if (type == LedgerEntryType.transfer) {
      return can(AppPermission.manageAccounts);
    }
    return isAdmin || categoriesForCurrentUser(type: type).isNotEmpty;
  }

  bool canModifyEntry(LedgerEntry entry, AppPermission permission) =>
      can(permission) && canViewEntry(entry) && canPostEntryType(entry.type);

  void _requireEntryCategory(LedgerEntry entry) {
    if (entry.type == LedgerEntryType.transfer) {
      _requirePermission(AppPermission.manageAccounts);
    } else if (!isAdmin) {
      final category = categoryForEntry(entry);
      if (category == null || !canUseCategory(category)) {
        throw StateError(
          'This demo role cannot use this transaction category.',
        );
      }
    }
  }

  bool can(AppPermission permission) {
    if (isAdmin) return true;
    if (permission == AppPermission.manageUsers) return false;
    return currentPermissionProfile.permissions.contains(permission);
  }

  bool canUseCategory(FinanceCategory category) {
    if (isAdmin) return true;
    return currentPermissionProfile.allowedCategoryIds.contains(category.id);
  }

  bool canEditCategory(FinanceCategory category) {
    if (isAdmin) return true;
    return can(AppPermission.manageCategories) &&
        currentPermissionProfile.editableCategoryIds.contains(category.id);
  }

  FinanceCategory? categoryForEntry(LedgerEntry entry) {
    for (final category in _categories) {
      if (category.name.toLowerCase() == entry.category.toLowerCase() &&
          category.type == entry.type) {
        return category;
      }
    }
    return null;
  }

  bool canViewEntry(LedgerEntry entry) {
    if (entry.isRestricted) return false;
    if (isAdmin) return true;
    if (entry.type == LedgerEntryType.transfer) return true;
    final category = categoryForEntry(entry);
    if (category == null) return false;
    return currentPermissionProfile.allowedCategoryIds.contains(category.id);
  }

  List<LedgerEntry> get _visibleEntries =>
      _entries.where(canViewEntry).toList(growable: false);

  List<FinanceCategory> categoriesForCurrentUser({
    LedgerEntryType? type,
    bool editableOnly = false,
  }) {
    return _categories
        .where((category) => type == null || category.type == type)
        .where(
          (category) => editableOnly
              ? canEditCategory(category)
              : canUseCategory(category),
        )
        .toList(growable: false);
  }

  Future<void> updatePermissionProfile(UserPermissionProfile profile) async {
    _requireAdmin();
    final original = permissionProfileFor(profile.username);
    if (original.isAdmin ||
        profile.permissions.contains(AppPermission.manageUsers)) {
      throw StateError(
        'Administrator permissions cannot be changed or delegated.',
      );
    }
    final allowed = profile.allowedCategoryIds
        .where((id) => _categories.any((category) => category.id == id))
        .toSet();
    final editable = profile.editableCategoryIds
        .where(allowed.contains)
        .toSet();
    _permissionProfiles[original.username] = _immutableProfile(
      original.copyWith(
        permissions: profile.permissions,
        allowedCategoryIds: allowed,
        editableCategoryIds: editable,
      ),
    );
    _recordSetupAudit('Updated user permissions', profile.displayName);
    notifyListeners();
  }

  Future<void> addUserAccount({
    required String username,
    required String displayName,
    required String role,
  }) async {
    _requireAdmin();
    final normalizedUsername = username.trim().toLowerCase();
    if (normalizedUsername.isEmpty || displayName.trim().isEmpty) {
      throw StateError('Username and display name are required.');
    }
    if (_staffAccounts.any(
      (account) => account.username == normalizedUsername,
    )) {
      throw StateError('A user with this username already exists.');
    }
    final allCategoryIds = _categories.map((category) => category.id).toSet();
    final account = StaffAccount(
      username: normalizedUsername,
      displayName: displayName.trim(),
      role: role.trim().isEmpty ? 'Staff' : role.trim(),
    );
    _staffAccounts.add(account);
    _permissionProfiles[normalizedUsername] = UserPermissionProfile(
      username: normalizedUsername,
      displayName: account.displayName,
      role: account.role,
      permissions: const {
        AppPermission.dashboard,
        AppPermission.ledger,
        AppPermission.createEntries,
      },
      allowedCategoryIds: allCategoryIds,
      editableCategoryIds: const {},
    );
    _recordSetupAudit('Added user', account.displayName);
    notifyListeners();
  }

  Future<void> updateUserAccount({
    required String username,
    required String displayName,
    required String role,
  }) async {
    _requireAdmin();
    final normalizedUsername = username.trim().toLowerCase();
    final index = _staffAccounts.indexWhere(
      (account) => account.username == normalizedUsername,
    );
    if (index == -1) throw StateError('User not found.');
    if (normalizedUsername == 'admin' && displayName.trim().isEmpty) {
      throw StateError('Admin display name is required.');
    }
    final profile = permissionProfileFor(normalizedUsername);
    _staffAccounts[index] = _staffAccounts[index].copyWith(
      displayName: displayName.trim(),
      role: role.trim().isEmpty ? 'Staff' : role.trim(),
    );
    _permissionProfiles[normalizedUsername] = profile.copyWith(
      displayName: displayName.trim(),
      role: role.trim().isEmpty ? 'Staff' : role.trim(),
    );
    _recordSetupAudit('Updated user', displayName.trim());
    notifyListeners();
  }

  Future<void> deleteUserAccount(String username) async {
    _requireAdmin();
    final requestedUsername = username.trim();
    final normalizedUsername = requestedUsername.toLowerCase();
    if (normalizedUsername == 'admin') {
      throw StateError('The admin account cannot be deleted.');
    }
    if (normalizedUsername == currentUsername.toLowerCase()) {
      throw StateError('You cannot delete the signed-in account.');
    }
    final account = _staffAccounts
        .where(
          (account) => account.username.toLowerCase() == normalizedUsername,
        )
        .firstOrNull;
    if (account == null) throw StateError('User not found.');
    _staffAccounts.removeWhere(
      (account) => account.username.toLowerCase() == normalizedUsername,
    );
    _permissionProfiles.remove(account.username);
    _recordSetupAudit('Deleted user', account.displayName);
    notifyListeners();
  }

  void _reconcilePermissionCategories() {
    final allCategoryIds = _categories.map((category) => category.id).toSet();
    for (final account in _staffAccounts) {
      final profile = permissionProfileFor(account.username);
      final allowed = profile.isAdmin
          ? allCategoryIds
          : profile.allowedCategoryIds.where(allCategoryIds.contains).toSet();
      final editable = profile.isAdmin
          ? allCategoryIds
          : profile.editableCategoryIds.where(allowed.contains).toSet();
      _permissionProfiles[account.username] = profile.copyWith(
        allowedCategoryIds: allowed,
        editableCategoryIds: editable,
      );
    }
  }

  double get totalFeesToCollect => _students.fold(
    0,
    (sum, student) =>
        sum + student.scheduledTuitionDue + student.scheduledHostelDue,
  );

  double get totalTuitionCollected => _visibleEntries
      .where((entry) => _isStudentFeeEntry(entry, StudentFeeType.tuition))
      .fold(0, (sum, entry) => sum + entry.amount);

  double tuitionCollectedForYear(int year) => _visibleEntries
      .where(
        (entry) =>
            _isStudentFeeEntry(entry, StudentFeeType.tuition) &&
            entry.createdAt.year == year,
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double tuitionCollectedForMonth(DateTime month) => _visibleEntries
      .where(
        (entry) =>
            _isStudentFeeEntry(entry, StudentFeeType.tuition) &&
            feeMonthKey(entry.createdAt) == feeMonthKey(month),
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double get totalReceivables => _students.fold(
    0.0,
    (total, student) =>
        total +
        tuitionDueForStudent(student.id) +
        hostelDueForStudent(student.id),
  );

  double get collectedFees => totalFeesToCollect - totalReceivables;

  double get collectionRate =>
      totalFeesToCollect == 0 ? 0 : collectedFees / totalFeesToCollect * 100;

  int get latePaymentCount => overdueStudents.length;

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  List<Student> get studentsWithDueDatePassed {
    final today = _dateOnly(DateTime.now());
    return _students.where((student) {
      final due = nextFeeDueDateForStudent(student.id);
      if (due == null) return false;
      return _dateOnly(due).isBefore(today);
    }).toList();
  }

  List<Student> get studentsDueToday {
    final today = _dateOnly(DateTime.now());
    return _students.where((student) {
      final due = nextFeeDueDateForStudent(student.id);
      if (due == null) return false;
      return _dateOnly(due) == today;
    }).toList();
  }

  List<Student> get studentsDueSoon {
    final today = _dateOnly(DateTime.now());
    return _students.where((student) {
      final due = nextFeeDueDateForStudent(student.id);
      if (due == null) return false;
      final days = _dateOnly(due).difference(today).inDays;
      return days > 0 && days <= 7;
    }).toList();
  }

  List<Student> get overdueStudents {
    final now = DateTime.now();
    return _students.where((student) {
      final due = nextFeeDueDateForStudent(student.id);
      if (due != null) return now.difference(due).inDays > 30;
      if (tuitionDueForStudent(student.id) == 0) return false;
      final previousMonth = DateTime(now.year, now.month - 1);
      final paidPreviousMonth = paymentsForStudent(
        student.id,
      ).any((entry) => _tuitionCoversMonth(entry, previousMonth));
      return now.month > 1 && !paidPreviousMonth;
    }).toList();
  }

  double incomeForMonth(DateTime month) => _visibleEntries
      .where((entry) => entry.type == LedgerEntryType.income)
      .fold(0, (sum, entry) => sum + reportEntryAmountForMonth(entry, month));

  double expenseForMonth(DateTime month) => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.expense &&
            entry.createdAt.year == month.year &&
            entry.createdAt.month == month.month,
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double incomeForYear(int year) {
    var total = 0.0;
    for (var month = 1; month <= 12; month++) {
      total += incomeForMonth(DateTime(year, month));
    }
    return total;
  }

  double cashReceivedForYear(int year) {
    var total = 0.0;
    for (var month = 1; month <= 12; month++) {
      total += cashReceivedForMonth(DateTime(year, month));
    }
    return total;
  }

  double expenseForYear(int year) {
    var total = 0.0;
    for (var month = 1; month <= 12; month++) {
      total += expenseForMonth(DateTime(year, month));
    }
    return total;
  }

  double refundForMonth(DateTime month) => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.refund &&
            entry.createdAt.year == month.year &&
            entry.createdAt.month == month.month,
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double investmentForMonth(DateTime month) => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.investment &&
            entry.createdAt.year == month.year &&
            entry.createdAt.month == month.month,
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double expenseForCategory(String category, DateTime month) => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.expense &&
            entry.category.toLowerCase().contains(category.toLowerCase()) &&
            entry.createdAt.year == month.year &&
            entry.createdAt.month == month.month,
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double get monthlyRevenue => cashReceivedForMonth(DateTime.now());
  double get monthlyExpenses => expenseForMonth(DateTime.now());
  double get yearlyRevenue => cashReceivedForYear(DateTime.now().year);
  double get yearlyExpenses => expenseForYear(DateTime.now().year);
  double get monthlyRefunds => refundForMonth(DateTime.now());
  double get monthlyInvestments => investmentForMonth(DateTime.now());
  double get netProfit => monthlyRevenue - monthlyRefunds - monthlyExpenses;
  double get grossProfit =>
      monthlyRevenue -
      monthlyRefunds -
      expenseForCategory('supplies', DateTime.now());
  double get profitMargin =>
      monthlyRevenue == 0 ? 0 : netProfit / monthlyRevenue * 100;
  double get operatingMargin => monthlyRevenue == 0
      ? 0
      : (monthlyRevenue - monthlyRefunds - monthlyExpenses) /
            monthlyRevenue *
            100;
  double get costPerStudent =>
      _students.isEmpty ? 0 : monthlyExpenses / _students.length;
  double get monthlyBudget =>
      _budgets.fold(0, (sum, budget) => sum + budget.monthlyAmount);
  double get budgetVariance => monthlyBudget - monthlyExpenses;
  double get expectedCollectionsNextMonth => _students.fold(
    0,
    (sum, student) =>
        sum +
        student.monthlyTuition +
        (student.isHostelResident
            ? student.annualHostelFee / student.feeBillingMonths
            : 0),
  );
  double get expectedRevenueNextMonth {
    final recurringOther = _visibleEntries
        .where(
          (entry) =>
              entry.type == LedgerEntryType.income &&
              entry.paymentFrequency == PaymentFrequency.recurring &&
              entry.tuitionDetails == null,
        )
        .fold<double>(0, (sum, entry) => sum + entry.amount);
    return expectedCollectionsNextMonth + recurringOther;
  }

  double get enrollmentRevenueForecast => _students.fold(
    0,
    (sum, student) =>
        sum + student.scheduledTuitionDue + student.scheduledHostelDue,
  );
  double get cashRunwayMonths =>
      monthlyExpenses <= 0 ? 0 : totalBalance / monthlyExpenses;

  List<FinanceAlert> get financeAlerts {
    final alerts = <FinanceAlert>[];
    final dueDatePassed = studentsWithDueDatePassed;
    if (dueDatePassed.isNotEmpty) {
      alerts.add(
        FinanceAlert(
          id: 'payment-due-date-passed',
          type: FinanceAlertType.overduePayments,
          severity: dueDatePassed.length >= 5
              ? FinanceAlertSeverity.critical
              : FinanceAlertSeverity.warning,
          title: 'Past Due',
          message:
              '${dueDatePassed.length} ${dueDatePassed.length == 1 ? 'student is' : 'students are'} behind on tuition',
          count: dueDatePassed.length,
        ),
      );
    }
    final dueToday = studentsDueToday;
    if (dueToday.isNotEmpty) {
      alerts.add(
        FinanceAlert(
          id: 'payments-due-today',
          type: FinanceAlertType.paymentsDueSoon,
          severity: FinanceAlertSeverity.warning,
          title: 'Payments Due Today',
          message:
              '${dueToday.length} ${dueToday.length == 1 ? 'payment is' : 'payments are'} due today',
          count: dueToday.length,
        ),
      );
    }
    final overdue = overdueStudents;
    if (overdue.isNotEmpty) {
      alerts.add(
        FinanceAlert(
          id: 'overdue-payments',
          type: FinanceAlertType.overduePayments,
          severity: overdue.length >= 5
              ? FinanceAlertSeverity.critical
              : FinanceAlertSeverity.warning,
          title: 'Over 30 Days Late',
          message:
              '${overdue.length} ${overdue.length == 1 ? 'student hasn\'t' : 'students haven\'t'} paid in over 30 days',
          count: overdue.length,
        ),
      );
    }
    final dueSoonCount = studentsDueSoon.length;
    if (dueSoonCount > 0) {
      alerts.add(
        FinanceAlert(
          id: 'payments-due-soon',
          type: FinanceAlertType.paymentsDueSoon,
          severity: FinanceAlertSeverity.warning,
          title: 'Payments Due Soon',
          message:
              '$dueSoonCount ${dueSoonCount == 1 ? 'payment is' : 'payments are'} due within the next 7 days',
          count: dueSoonCount,
        ),
      );
    }
    if (collectionRate < collectionTarget) {
      alerts.add(
        FinanceAlert(
          id: 'collection-rate-low',
          type: FinanceAlertType.collectionRateLow,
          severity: FinanceAlertSeverity.warning,
          title: 'Collection Rate Low',
          message:
              'Collection is below the ${collectionTarget.toStringAsFixed(0)}% target',
        ),
      );
    }
    if (monthlyExpenses > monthlyBudget) {
      alerts.add(
        FinanceAlert(
          id: 'budget-exceeded',
          type: FinanceAlertType.budgetExceeded,
          severity: monthlyExpenses > monthlyBudget * 1.1
              ? FinanceAlertSeverity.critical
              : FinanceAlertSeverity.warning,
          title: 'Over Budget',
          message: 'This month\'s expenses have gone over the set budget',
        ),
      );
    }
    return alerts;
  }

  List<String> get dashboardAlerts =>
      financeAlerts.map((a) => a.message).toList();

  Student? studentById(String id) {
    for (final student in _students) {
      if (student.id == id) return student;
    }
    return null;
  }

  double tuitionPaidForStudent(String studentId) => _visibleEntries
      .where(
        (entry) =>
            _entryBelongsToStudent(entry, studentId) &&
            _isStudentFeeEntry(entry, StudentFeeType.tuition),
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double tuitionDueForStudent(String studentId) {
    final student = studentById(studentId);
    if (student == null) return 0;
    return (student.scheduledTuitionDue - tuitionPaidForStudent(studentId))
        .clamp(0, double.infinity);
  }

  double hostelPaidForStudent(String studentId) => _visibleEntries
      .where(
        (entry) =>
            _entryBelongsToStudent(entry, studentId) &&
            _isStudentFeeEntry(entry, StudentFeeType.hostel),
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double hostelDueForStudent(String studentId) {
    final student = studentById(studentId);
    if (student == null || !student.isHostelResident) return 0;
    return (student.scheduledHostelDue - hostelPaidForStudent(studentId)).clamp(
      0,
      double.infinity,
    );
  }

  DateTime? nextFeeDueDateForStudent(String studentId) {
    final student = studentById(studentId);
    if (student != null && tuitionDueForStudent(studentId) == 0) return null;
    DateTime? due;
    for (final entry in paymentsForStudent(studentId)) {
      final tuition = entry.tuitionDetails;
      if (tuition?.feeType != StudentFeeType.tuition) continue;
      final date = calculatedDueDate(tuition, paymentDate: entry.createdAt);
      if (date != null && (due == null || date.isAfter(due))) due = date;
    }
    return due ?? student?.nextDueDate;
  }

  List<LedgerEntry> paymentsForStudent(String studentId) => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.income &&
            _entryBelongsToStudent(entry, studentId),
      )
      .toList();

  bool _entryBelongsToStudent(LedgerEntry entry, String studentId) =>
      entry.studentId == studentId ||
      entry.tuitionDetails?.studentId == studentId;

  bool _isStudentFeeEntry(LedgerEntry entry, StudentFeeType feeType) {
    if (entry.type != LedgerEntryType.income) return false;
    final details = entry.tuitionDetails;
    if (details != null) return details.feeType == feeType;

    final category = entry.category.trim().toLowerCase();
    return switch (feeType) {
      StudentFeeType.tuition =>
        category == 'tuition' || category == 'tuition fees',
      StudentFeeType.hostel =>
        category == 'hostel' || category == 'hostel fees',
    };
  }

  Map<String, double> feeCategoriesForStudent(String studentId) {
    final totals = <String, double>{};
    for (final entry in paymentsForStudent(studentId)) {
      totals.update(
        entry.category,
        (value) => value + entry.amount,
        ifAbsent: () => entry.amount,
      );
    }
    return totals;
  }

  double get totalBalance =>
      _accounts.fold(0, (sum, account) => sum + account.balance);

  double get todayIncome => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.income && _isToday(entry.createdAt),
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double get todayExpense => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.expense && _isToday(entry.createdAt),
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  double cashReceivedForMonth(DateTime month) => _visibleEntries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.income &&
            entry.createdAt.year == month.year &&
            entry.createdAt.month == month.month,
      )
      .fold(0, (sum, entry) => sum + entry.amount);

  DateTime? calculatedDueDate(
    TuitionDetails? tuition, {
    DateTime? paymentDate,
  }) {
    if (tuition == null || tuition.paidMonths.isEmpty) return null;
    final start = paymentDate ?? DateTime.now();
    final paidDates =
        tuition.paidMonths
            .map((value) => feeMonthDate(value, fallbackYear: start.year))
            .toList()
          ..sort();
    final lastPaidMonth = paidDates.last;
    return DateTime(lastPaidMonth.year, lastPaidMonth.month + 1, 1);
  }

  bool _tuitionCoversMonth(LedgerEntry entry, DateTime month) {
    final paidMonths = entry.tuitionDetails?.paidMonths ?? const [];
    return paidMonths.any(
      (value) =>
          feeMonthMatches(value, month, fallbackYear: entry.createdAt.year),
    );
  }

  Future<void> addEntry({
    required LedgerEntryType type,
    required String accountId,
    required String category,
    required String description,
    required double amount,
    String? targetAccountId,
    String? studentId,
    PaymentFrequency paymentFrequency = PaymentFrequency.oneTime,
    List<int> recurringMonths = const [],
    double? monthlyAmount,
    DateTime? dueDate,
    String voucherName = '',
    List<Receipt> receipts = const [],
    TuitionDetails? tuitionDetails,
    DateTime? transactionDate,
  }) async {
    _requirePermission(AppPermission.createEntries);
    final effectiveDate = transactionDate ?? DateTime.now();
    final effectiveDueDate =
        calculatedDueDate(tuitionDetails, paymentDate: effectiveDate) ??
        dueDate;
    final entry = LedgerEntry(
      id: _newEntryId(),
      type: type,
      accountId: accountId,
      targetAccountId: targetAccountId,
      category: category,
      description: description,
      amount: amount,
      studentId: studentId ?? tuitionDetails?.studentId,
      paymentFrequency: paymentFrequency,
      recurringMonths: recurringMonths,
      monthlyAmount: monthlyAmount,
      dueDate: effectiveDueDate,
      voucherName: voucherName,
      receipts: List.unmodifiable(receipts),
      createdBy: currentUser,
      createdAt: effectiveDate,
      tuitionDetails: tuitionDetails,
    );
    _validateEntry(entry);
    _requireEntryCategory(entry);
    _entries.insert(0, entry);
    _applyEntry(entry);
    _auditEvents.insert(
      0,
      AuditEvent(
        id: 'AU-${1000 + _auditEvents.length + 1}',
        actor: currentUser,
        action: 'Created ${type.name}',
        detail: description,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  Future<void> updateEntry({
    required String entryId,
    required LedgerEntryType type,
    required String accountId,
    required String category,
    required String description,
    required double amount,
    String? targetAccountId,
    String? studentId,
    PaymentFrequency paymentFrequency = PaymentFrequency.oneTime,
    List<int> recurringMonths = const [],
    double? monthlyAmount,
    DateTime? dueDate,
    String voucherName = '',
    List<Receipt> receipts = const [],
    TuitionDetails? tuitionDetails,
    DateTime? transactionDate,
  }) async {
    _requirePermission(AppPermission.editEntries);
    final index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index == -1) throw StateError('Transaction not found.');
    final previous = _entries[index];
    if (!canModifyEntry(previous, AppPermission.editEntries)) {
      throw StateError('This demo role cannot edit this transaction.');
    }
    final effectiveDate = transactionDate ?? previous.createdAt;
    final effectiveDueDate =
        calculatedDueDate(tuitionDetails, paymentDate: effectiveDate) ??
        dueDate;
    final updated = LedgerEntry(
      id: previous.id,
      type: type,
      accountId: accountId,
      targetAccountId: targetAccountId,
      category: category,
      description: description,
      amount: amount,
      studentId: studentId ?? tuitionDetails?.studentId,
      paymentFrequency: paymentFrequency,
      recurringMonths: recurringMonths,
      monthlyAmount: monthlyAmount,
      dueDate: effectiveDueDate,
      voucherName: voucherName,
      receipts: List.unmodifiable(receipts),
      createdBy: previous.createdBy,
      createdAt: effectiveDate,
      tuitionDetails: tuitionDetails,
    );
    _validateEntry(updated);
    _requireEntryCategory(updated);
    _applyEntry(previous, multiplier: -1);
    _entries[index] = updated;
    _applyEntry(updated);
    _auditEvents.insert(
      0,
      AuditEvent(
        id: 'AU-${1000 + _auditEvents.length + 1}',
        actor: currentUser,
        action: 'Edited transaction',
        detail: '${updated.id}: ${updated.description}',
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  Future<void> deleteEntry(String entryId) async {
    _requirePermission(AppPermission.deleteEntries);
    final existing = _entries.where((entry) => entry.id == entryId).firstOrNull;
    if (existing == null) {
      throw StateError('Transaction not found.');
    }
    if (!canModifyEntry(existing, AppPermission.deleteEntries)) {
      throw StateError('This demo role cannot delete this transaction.');
    }
    _applyEntry(existing, multiplier: -1);
    _entries.removeWhere((entry) => entry.id == entryId);
    _auditEvents.insert(
      0,
      AuditEvent(
        id: 'AU-${1000 + _auditEvents.length + 1}',
        actor: currentUser,
        action: 'Deleted transaction',
        detail: _deletedEntryAuditDetail(existing),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  Future<void> addAccount({
    required String name,
    required String kind,
    required String iconKey,
    required double openingBalance,
  }) async {
    _requirePermission(AppPermission.manageAccounts);
    if (!openingBalance.isFinite) {
      throw StateError('Opening balance must be finite.');
    }
    _accounts.add(
      SchoolAccount(
        id: 'account-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        kind: kind,
        balance: openingBalance,
        iconKey: iconKey,
      ),
    );
    _recordSetupAudit('Added account', name);
    notifyListeners();
  }

  Future<void> addCategory({
    required String name,
    required LedgerEntryType type,
    required String iconKey,
  }) async {
    _requirePermission(AppPermission.manageCategories);
    _categories.add(
      FinanceCategory(
        id: 'category-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        type: type,
        iconKey: iconKey,
      ),
    );
    _recordSetupAudit('Added category', name);
    _reconcilePermissionCategories();
    notifyListeners();
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required LedgerEntryType type,
    required String iconKey,
  }) async {
    _requirePermission(AppPermission.manageCategories);
    final index = _categories.indexWhere((category) => category.id == id);
    if (index == -1) throw StateError('Category not found.');
    final oldCategory = _categories[index];
    if (!canEditCategory(oldCategory)) {
      throw StateError('This demo role cannot edit this category.');
    }
    _categories[index] = oldCategory.copyWith(
      name: name,
      type: type,
      iconKey: iconKey,
    );
    for (var entryIndex = 0; entryIndex < _entries.length; entryIndex++) {
      final entry = _entries[entryIndex];
      if (entry.category == oldCategory.name &&
          entry.type == oldCategory.type) {
        _entries[entryIndex] = entry.copyWith(category: name);
      }
    }
    _recordSetupAudit('Updated category', '${oldCategory.name} to $name');
    _reconcilePermissionCategories();
    notifyListeners();
  }

  Future<void> addStudent({
    required String studentId,
    required String name,
    required String grade,
    required double monthlyTuition,
    required String guardianName,
    required String phone,
    double discountPercent = 0,
    bool isHostelResident = false,
    double monthlyHostelFee = 0,
    StudentAttendanceType attendanceType = StudentAttendanceType.fullDay,
    DateTime? dateOfBirth,
    String address = '',
    String remark = '',
    String? academicYear,
    int? feeStartMonth,
    int? feeEndMonth,
  }) async {
    _requirePermission(AppPermission.manageStudents);
    _validateStudentFees(monthlyTuition, monthlyHostelFee, discountPercent);
    final nextDue = DateTime(DateTime.now().year, DateTime.now().month + 1, 1);
    final effectiveAcademicYear =
        academicYear ?? academicYearFor(DateTime.now());
    final effectiveFeeStartMonth =
        feeStartMonth ??
        defaultFeeStartMonthForClass(
          grade,
          academicYear: effectiveAcademicYear,
        );
    final effectiveFeeEndMonth =
        feeEndMonth ??
        defaultFeeEndMonthForClass(grade, academicYear: effectiveAcademicYear);
    final feeMonths = feeMonthCountBetween(
      effectiveFeeStartMonth,
      effectiveFeeEndMonth,
    );
    final billingMonths = feeMonths <= 0 ? schoolFeeMonthsPerYear : feeMonths;
    final annualSchoolFee = monthlyTuition * billingMonths;
    final annualHostelFee = isHostelResident
        ? monthlyHostelFee * billingMonths
        : 0.0;
    if (!annualSchoolFee.isFinite || !annualHostelFee.isFinite) {
      throw StateError('Calculated fees exceed the supported numeric range.');
    }
    if (_students.any(
      (student) =>
          student.id.trim().toLowerCase() == studentId.trim().toLowerCase(),
    )) {
      throw StateError('A student with this ID already exists.');
    }
    _students.add(
      Student(
        id: studentId,
        name: name,
        grade: grade,
        annualSchoolFee: annualSchoolFee,
        guardianName: guardianName,
        phone: phone,
        enrollmentDate: DateTime.now(),
        nextDueDate: nextDue,
        discountPercent: discountPercent,
        dateOfBirth: dateOfBirth,
        address: address,
        remark: remark,
        isHostelResident: isHostelResident,
        annualHostelFee: annualHostelFee,
        attendanceType: attendanceType,
        academicYear: effectiveAcademicYear,
        feeStartMonth: effectiveFeeStartMonth,
        feeEndMonth: effectiveFeeEndMonth,
      ),
    );
    _recordSetupAudit('Added student', '$studentId: $name');
    notifyListeners();
  }

  Future<void> updateStudent({
    required String studentId,
    required String name,
    required String grade,
    required double monthlyTuition,
    required String guardianName,
    required String phone,
    double discountPercent = 0,
    bool isHostelResident = false,
    double monthlyHostelFee = 0,
    StudentAttendanceType? attendanceType,
    DateTime? dateOfBirth,
    String address = '',
    String remark = '',
    String? academicYear,
    int? feeStartMonth,
    int? feeEndMonth,
  }) async {
    _requirePermission(AppPermission.manageStudents);
    _validateStudentFees(monthlyTuition, monthlyHostelFee, discountPercent);
    final existing = studentById(studentId);
    if (existing == null) throw StateError('Student not found.');
    final effectiveAcademicYear = academicYear ?? existing.academicYear;
    final effectiveFeeStartMonth =
        feeStartMonth ??
        (isOctNovClass(grade) && !isOctNovClass(existing.grade)
            ? defaultFeeStartMonthForClass(
                grade,
                academicYear: effectiveAcademicYear,
              )
            : existing.feeStartMonth);
    final effectiveFeeEndMonth =
        feeEndMonth ??
        (isOctNovClass(grade) && !isOctNovClass(existing.grade)
            ? defaultFeeEndMonthForClass(
                grade,
                academicYear: effectiveAcademicYear,
              )
            : existing.feeEndMonth);
    final feeMonths = feeMonthCountBetween(
      effectiveFeeStartMonth,
      effectiveFeeEndMonth,
    );
    final billingMonths = feeMonths <= 0 ? schoolFeeMonthsPerYear : feeMonths;
    final annualSchoolFee = monthlyTuition * billingMonths;
    final annualHostelFee = isHostelResident
        ? monthlyHostelFee * billingMonths
        : 0.0;
    if (!annualSchoolFee.isFinite || !annualHostelFee.isFinite) {
      throw StateError('Calculated fees exceed the supported numeric range.');
    }
    final index = _students.indexWhere((student) => student.id == studentId);
    _students[index] = Student(
      id: studentId,
      name: name,
      grade: grade,
      annualSchoolFee: annualSchoolFee,
      guardianName: guardianName,
      phone: phone,
      enrollmentDate: existing.enrollmentDate,
      nextDueDate: existing.nextDueDate,
      discountPercent: discountPercent,
      dateOfBirth: dateOfBirth,
      address: address,
      remark: remark,
      isHostelResident: isHostelResident,
      annualHostelFee: isHostelResident ? annualHostelFee : 0,
      attendanceType: attendanceType ?? existing.attendanceType,
      academicYear: effectiveAcademicYear,
      feeStartMonth: effectiveFeeStartMonth,
      feeEndMonth: effectiveFeeEndMonth,
    );
    _recordSetupAudit('Updated student', '$studentId: $name');
    notifyListeners();
  }

  Future<void> deleteStudent(String studentId) async {
    _requirePermission(AppPermission.manageStudents);
    if (_entries.any((entry) => _entryBelongsToStudent(entry, studentId))) {
      throw StateError('Cannot delete a student with payment records.');
    }
    _students.removeWhere((student) => student.id == studentId);
    _recordSetupAudit('Deleted student', studentId);
    notifyListeners();
  }

  Future<void> deleteAccount(String accountId) async {
    _requirePermission(AppPermission.manageAccounts);
    if (_entries.any(
      (entry) =>
          entry.accountId == accountId || entry.targetAccountId == accountId,
    )) {
      throw StateError('Cannot delete an account used by transactions.');
    }
    _accounts.removeWhere((account) => account.id == accountId);
    _recordSetupAudit('Deleted account', accountId);
    notifyListeners();
  }

  Future<void> deleteCategory(String categoryName) async {
    _requirePermission(AppPermission.manageCategories);
    final matching = _categories.where(
      (category) => category.name == categoryName,
    );
    if (matching.any((category) => !canEditCategory(category))) {
      throw StateError('This demo role cannot delete this category.');
    }
    if (_entries.any((entry) => entry.category == categoryName)) {
      throw StateError('Cannot delete a category used by transactions.');
    }
    _categories.removeWhere((category) => category.name == categoryName);
    _recordSetupAudit('Deleted category', categoryName);
    _reconcilePermissionCategories();
    notifyListeners();
  }

  Future<Map<String, dynamic>> backupSnapshot() async {
    _requireAdmin();
    return {
      'generated_at': DateTime.now().toIso8601String(),
      'accounts': [
        for (final account in _accounts)
          {
            'id': account.id,
            'name': account.name,
            'kind': account.kind,
            'balance': account.balance,
            'icon_key': account.iconKey,
          },
      ],
      'categories': [
        for (final category in _categories)
          {
            'id': category.id,
            'name': category.name,
            'type': category.type.name,
            'icon_key': category.iconKey,
          },
      ],
      'users': [
        for (final account in _staffAccounts)
          {
            'username': account.username,
            'display_name': account.displayName,
            'role': account.role,
            'permissions': permissionProfileFor(
              account.username,
            ).permissions.map((permission) => permission.name).toList(),
            'allowed_category_ids': permissionProfileFor(
              account.username,
            ).allowedCategoryIds.toList(),
            'editable_category_ids': permissionProfileFor(
              account.username,
            ).editableCategoryIds.toList(),
          },
      ],
      'students': [
        for (final student in _students)
          {
            'id': student.id,
            'name': student.name,
            'grade': student.grade,
            'annual_school_fee': student.annualSchoolFee,
            'monthly_tuition': student.monthlyTuition,
            'guardian_name': student.guardianName,
            'phone': student.phone,
            'enrollment_date': student.enrollmentDate?.toIso8601String(),
            'next_due_date': nextFeeDueDateForStudent(
              student.id,
            )?.toIso8601String(),
            'attendance': student.attendanceType.name,
            'discount_percent': student.discountPercent,
            'date_of_birth': student.dateOfBirth?.toIso8601String(),
            'address': student.address,
            'remark': student.remark,
            'is_hostel_resident': student.isHostelResident,
            'annual_hostel_fee': student.annualHostelFee,
            'academic_year': student.academicYear,
            'fee_start_month': student.feeStartMonth,
            'fee_end_month': student.feeEndMonth,
          },
      ],
      'grade_fee_plans': [
        for (final plan in _gradeFeePlans)
          {
            'grade': plan.grade,
            'monthly_tuition': plan.monthlyTuition,
            'annual_other_fees': plan.annualOtherFees,
          },
      ],
      'budgets': [
        for (final budget in _budgets)
          {'category': budget.category, 'monthly_amount': budget.monthlyAmount},
      ],
      'transactions': [
        for (final entry in _entries)
          {
            'id': entry.id,
            'type': entry.type.name,
            'category': entry.category,
            'description': entry.description,
            'amount': entry.amount,
            'account_id': entry.accountId,
            'target_account_id': entry.targetAccountId,
            'student_id': entry.studentId,
            'payment_frequency': entry.paymentFrequency.name,
            'recurring_months': entry.recurringMonths,
            'monthly_amount': entry.monthlyAmount,
            'due_date': entry.dueDate?.toIso8601String(),
            'voucher_name': entry.voucherName,
            'created_by': entry.createdBy,
            'transaction_at': entry.createdAt.toIso8601String(),
            if (entry.tuitionDetails != null)
              'tuition_details': {
                'student_id': entry.tuitionDetails!.studentId,
                'student_name': entry.tuitionDetails!.studentName,
                'tuition_per_month': entry.tuitionDetails!.tuitionPerMonth,
                'paid_months': entry.tuitionDetails!.paidMonths,
                'installment_type': entry.tuitionDetails!.installmentType.name,
                'discount_percent': entry.tuitionDetails!.discountPercent,
                'fee_type': entry.tuitionDetails!.feeType.name,
              },
          },
      ],
      'audit': [
        for (final event in _auditEvents)
          {
            'id': event.id,
            'actor': event.actor,
            'action': event.action,
            'detail': event.detail,
            'created_at': event.createdAt.toIso8601String(),
          },
      ],
    };
  }

  void _recordSetupAudit(String action, String detail) {
    _auditEvents.insert(
      0,
      AuditEvent(
        id: 'AU-${1000 + _auditEvents.length + 1}',
        actor: currentUser,
        action: action,
        detail: detail,
        createdAt: DateTime.now(),
      ),
    );
  }

  void _validateStudentFees(double tuition, double hostel, double discount) {
    if (!tuition.isFinite ||
        tuition < 0 ||
        !hostel.isFinite ||
        hostel < 0 ||
        !discount.isFinite ||
        discount < 0 ||
        discount > 100) {
      throw StateError(
        'Fees must be finite and non-negative, and discounts must be 0–100%.',
      );
    }
  }

  void _validateEntry(LedgerEntry entry) {
    if (!entry.amount.isFinite || entry.amount <= 0) {
      throw StateError('Enter a finite amount above zero.');
    }
    final monthlyAmount = entry.monthlyAmount;
    if (monthlyAmount != null &&
        (!monthlyAmount.isFinite || monthlyAmount < 0)) {
      throw StateError('Monthly amount must be finite and non-negative.');
    }
    final tuition = entry.tuitionDetails;
    if (tuition != null) {
      _validateStudentFees(tuition.tuitionPerMonth, 0, tuition.discountPercent);
    }
    bool hasAccount(String? id) => _accounts.any((account) => account.id == id);
    if (!hasAccount(entry.accountId)) throw StateError('Account not found.');
    if (entry.type == LedgerEntryType.transfer &&
        (!hasAccount(entry.targetAccountId) ||
            entry.targetAccountId == entry.accountId)) {
      throw StateError('Choose a different destination account.');
    }
  }

  void _applyEntry(LedgerEntry entry, {double multiplier = 1}) {
    _updateAccount(entry.accountId, (balance) {
      return switch (entry.type) {
        LedgerEntryType.income => balance + entry.amount * multiplier,
        LedgerEntryType.expense => balance - entry.amount * multiplier,
        LedgerEntryType.investment => balance + entry.amount * multiplier,
        LedgerEntryType.refund => balance - entry.amount * multiplier,
        LedgerEntryType.transfer => balance - entry.amount * multiplier,
      };
    });
    if (entry.type == LedgerEntryType.transfer &&
        entry.targetAccountId != null) {
      _updateAccount(
        entry.targetAccountId!,
        (balance) => balance + entry.amount * multiplier,
      );
    }
  }

  String _deletedEntryAuditDetail(LedgerEntry entry) {
    final details = [
      'ID ${entry.id}',
      entry.type.name,
      entry.description,
      'amount ${entry.amount.toStringAsFixed(2)}',
      'category ${entry.category}',
      'account ${entry.accountId}',
      if (entry.targetAccountId != null) 'target ${entry.targetAccountId}',
      if (entry.tuitionDetails != null)
        'student ${entry.tuitionDetails!.studentId}',
    ];
    return details.join(' | ');
  }

  void _updateAccount(
    String accountId,
    double Function(double balance) update,
  ) {
    final index = _accounts.indexWhere((account) => account.id == accountId);
    if (index == -1) return;
    _accounts[index] = _accounts[index].copyWith(
      balance: update(_accounts[index].balance),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
