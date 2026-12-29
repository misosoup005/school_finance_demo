import 'dart:typed_data';

class Receipt {
  const Receipt(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

enum LedgerEntryType { income, expense, investment, refund, transfer }

enum StudentAttendanceType { fullDay, partTime }

enum FinanceAlertType {
  overduePayments,
  paymentsDueSoon,
  collectionRateLow,
  budgetExceeded,
}

enum FinanceAlertSeverity { info, warning, critical }

class FinanceAlert {
  const FinanceAlert({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    this.count,
  });

  final String id;
  final FinanceAlertType type;
  final FinanceAlertSeverity severity;
  final String title;
  final String message;
  final int? count;
}

enum TuitionInstallmentType { monthly, quarterly, payHalf }

enum PaymentFrequency { recurring, oneTime }

enum StudentFeeType { tuition, hostel }

enum AppPermission {
  dashboard,
  ledger,
  reports,
  students,
  setup,
  audit,
  createEntries,
  editEntries,
  deleteEntries,
  manageStudents,
  manageAccounts,
  manageCategories,
  manageUsers,
}

const schoolFeeMonthsPerYear = 10;

int feeMonthKey(DateTime month) => month.year * 100 + month.month;

String academicYearFor(DateTime date) {
  final startYear = date.month >= 6 ? date.year : date.year - 1;
  return '$startYear-${startYear + 1}';
}

int academicYearStartYear(String? academicYear, [DateTime? fallback]) {
  final match = RegExp(r'(\d{4})').firstMatch((academicYear ?? '').trim());
  if (match != null) {
    final year = int.tryParse(match.group(1)!);
    if (year != null) return year;
  }
  final date = fallback ?? DateTime.now();
  return date.month >= 6 ? date.year : date.year - 1;
}

bool isOctNovClass(String grade) {
  final normalized = grade.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  return normalized.contains('oct') && normalized.contains('nov');
}

int defaultFeeStartMonth([DateTime? now]) {
  final date = now ?? DateTime.now();
  final startYear = date.month >= 6 ? date.year : date.year - 1;
  return feeMonthKey(DateTime(startYear, 6));
}

int defaultFeeEndMonth([DateTime? now]) {
  final date = now ?? DateTime.now();
  final startYear = date.month >= 6 ? date.year : date.year - 1;
  return feeMonthKey(DateTime(startYear + 1, 3));
}

int defaultFeeStartMonthForClass(
  String grade, {
  String? academicYear,
  DateTime? now,
}) {
  if (!isOctNovClass(grade)) return defaultFeeStartMonth(now);
  return feeMonthKey(DateTime(academicYearStartYear(academicYear, now), 5));
}

int defaultFeeEndMonthForClass(
  String grade, {
  String? academicYear,
  DateTime? now,
}) {
  if (!isOctNovClass(grade)) return defaultFeeEndMonth(now);
  return feeMonthKey(DateTime(academicYearStartYear(academicYear, now), 10));
}

DateTime feeMonthDate(int value, {required int fallbackYear}) {
  if (value >= 100001) {
    final year = value ~/ 100;
    final month = value % 100;
    if (month >= 1 && month <= 12) return DateTime(year, month);
  }
  return DateTime(fallbackYear, value.clamp(1, 12).toInt());
}

bool feeMonthMatches(int value, DateTime month, {required int fallbackYear}) {
  final decoded = feeMonthDate(value, fallbackYear: fallbackYear);
  return decoded.year == month.year && decoded.month == month.month;
}

int feeMonthCountBetween(int? startMonth, int? endMonth) {
  if (startMonth == null || endMonth == null) return schoolFeeMonthsPerYear;
  final start = feeMonthDate(startMonth, fallbackYear: DateTime.now().year);
  final end = feeMonthDate(endMonth, fallbackYear: start.year);
  final diff = (end.year - start.year) * 12 + end.month - start.month + 1;
  if (diff <= 0) return 0;
  return diff;
}

String feeMonthLabel(int? value) {
  if (value == null) return 'Not set';
  final date = feeMonthDate(value, fallbackYear: DateTime.now().year);
  return '${date.year}-${date.month.toString().padLeft(2, '0')}';
}

int? parseFeeMonth(String value) {
  final text = value.trim();
  final match = RegExp(r'^(\d{4})[-/]?(\d{1,2})$').firstMatch(text);
  if (match == null) return null;
  final year = int.tryParse(match.group(1)!);
  final month = int.tryParse(match.group(2)!);
  if (year == null || month == null) return null;
  if (year < 2000 || year > 2100 || month < 1 || month > 12) return null;
  return (year * 100) + month;
}

class StaffAccount {
  const StaffAccount({
    required this.username,
    required this.displayName,
    required this.role,
  });

  final String username;
  final String displayName;
  final String role;

  StaffAccount copyWith({String? displayName, String? role}) {
    return StaffAccount(
      username: username,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
    );
  }
}

class UserPermissionProfile {
  const UserPermissionProfile({
    required this.username,
    required this.displayName,
    required this.role,
    required this.permissions,
    required this.allowedCategoryIds,
    required this.editableCategoryIds,
  });

  final String username;
  final String displayName;
  final String role;
  final Set<AppPermission> permissions;
  final Set<String> allowedCategoryIds;
  final Set<String> editableCategoryIds;

  bool get isAdmin => username == 'admin';

  UserPermissionProfile copyWith({
    String? displayName,
    String? role,
    Set<AppPermission>? permissions,
    Set<String>? allowedCategoryIds,
    Set<String>? editableCategoryIds,
  }) {
    return UserPermissionProfile(
      username: username,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      allowedCategoryIds: allowedCategoryIds ?? this.allowedCategoryIds,
      editableCategoryIds: editableCategoryIds ?? this.editableCategoryIds,
    );
  }
}

class GradeFeePlan {
  const GradeFeePlan({
    required this.grade,
    required this.monthlyTuition,
    this.annualOtherFees = 0,
  });

  final String grade;
  final double monthlyTuition;
  final double annualOtherFees;

  double get annualTotal =>
      monthlyTuition * schoolFeeMonthsPerYear + annualOtherFees;
}

class BudgetPlan {
  const BudgetPlan({required this.category, required this.monthlyAmount});

  final String category;
  final double monthlyAmount;
}

class Student {
  Student({
    required this.id,
    required this.name,
    required this.grade,
    double? annualSchoolFee,
    double? monthlyTuition,
    this.guardianName = '',
    this.phone = '',
    this.enrollmentDate,
    this.nextDueDate,
    this.discountPercent = 0,
    this.dateOfBirth,
    this.address = '',
    this.remark = '',
    this.isHostelResident = false,
    this.annualHostelFee = 0,
    this.attendanceType = StudentAttendanceType.fullDay,
    String? academicYear,
    int? feeStartMonth,
    int? feeEndMonth,
  }) : annualSchoolFee =
           annualSchoolFee ?? (monthlyTuition ?? 0) * schoolFeeMonthsPerYear,
       academicYear = academicYear ?? academicYearFor(DateTime.now()),
       feeStartMonth = feeStartMonth ?? defaultFeeStartMonth(),
       feeEndMonth = feeEndMonth ?? defaultFeeEndMonth();

  final String id;
  final String name;
  final String grade;
  final double annualSchoolFee;
  final String guardianName;
  final String phone;
  final DateTime? enrollmentDate;
  final DateTime? nextDueDate;
  final double discountPercent;
  final DateTime? dateOfBirth;
  final String address;
  final String remark;
  final bool isHostelResident;
  final double annualHostelFee;
  final StudentAttendanceType attendanceType;
  final String academicYear;
  final int feeStartMonth;
  final int feeEndMonth;

  int get feeBillingMonths {
    final count = feeMonthCountBetween(feeStartMonth, feeEndMonth);
    return count <= 0 ? schoolFeeMonthsPerYear : count;
  }

  double get grossMonthlyTuition => annualSchoolFee / feeBillingMonths;
  double get netAnnualSchoolFee =>
      annualSchoolFee * (1 - discountPercent.clamp(0, 100) / 100);
  double get monthlyTuition => netAnnualSchoolFee / feeBillingMonths;
  int get scheduledFeeMonths =>
      feeMonthCountBetween(feeStartMonth, feeEndMonth);
  double get scheduledTuitionDue => netAnnualSchoolFee;
  double get scheduledHostelDue => isHostelResident ? annualHostelFee : 0;
}

class SchoolAccount {
  const SchoolAccount({
    required this.id,
    required this.name,
    required this.kind,
    required this.balance,
    required this.iconKey,
  });

  final String id;
  final String name;
  final String kind;
  final double balance;
  final String iconKey;

  SchoolAccount copyWith({double? balance}) {
    return SchoolAccount(
      id: id,
      name: name,
      kind: kind,
      balance: balance ?? this.balance,
      iconKey: iconKey,
    );
  }
}

class FinanceCategory {
  const FinanceCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
  });

  final String id;
  final String name;
  final LedgerEntryType type;
  final String iconKey;

  FinanceCategory copyWith({
    String? id,
    String? name,
    LedgerEntryType? type,
    String? iconKey,
  }) {
    return FinanceCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
    );
  }
}

class TuitionDetails {
  const TuitionDetails({
    required this.studentName,
    required this.studentId,
    required this.tuitionPerMonth,
    required this.paidMonths,
    this.installmentType = TuitionInstallmentType.monthly,
    this.discountPercent = 0,
    this.feeType = StudentFeeType.tuition,
  });

  final String studentName;
  final String studentId;
  final double tuitionPerMonth;
  final List<int> paidMonths;
  final TuitionInstallmentType installmentType;
  final double discountPercent;
  final StudentFeeType feeType;

  double get grossAmount => tuitionPerMonth * paidMonths.length;
  double get discountAmount => 0;
  double get payableAmount => grossAmount;
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.accountId,
    required this.category,
    required this.description,
    required this.amount,
    required this.createdBy,
    required this.createdAt,
    this.targetAccountId,
    this.studentId,
    this.paymentFrequency = PaymentFrequency.oneTime,
    this.recurringMonths = const [],
    this.monthlyAmount,
    this.dueDate,
    this.voucherName = '',
    this.receipts = const [],
    this.tuitionDetails,
    this.isRestricted = false,
  });

  final String id;
  final LedgerEntryType type;
  final String accountId;
  final String? targetAccountId;
  final String? studentId;
  final PaymentFrequency paymentFrequency;
  final List<int> recurringMonths;
  final double? monthlyAmount;
  final DateTime? dueDate;
  final String voucherName;
  final List<Receipt> receipts;
  final String category;
  final String description;
  final double amount;
  final String createdBy;
  final DateTime createdAt;
  final TuitionDetails? tuitionDetails;
  final bool isRestricted;

  LedgerEntry copyWith({String? category}) {
    return LedgerEntry(
      id: id,
      type: type,
      accountId: accountId,
      category: category ?? this.category,
      description: description,
      amount: amount,
      createdBy: createdBy,
      createdAt: createdAt,
      targetAccountId: targetAccountId,
      studentId: studentId,
      paymentFrequency: paymentFrequency,
      recurringMonths: recurringMonths,
      monthlyAmount: monthlyAmount,
      dueDate: dueDate,
      voucherName: voucherName,
      receipts: receipts,
      tuitionDetails: tuitionDetails,
      isRestricted: isRestricted,
    );
  }
}

/// A receipt changes the cash balance once. Reports spread it over the
/// selected months, stopping when the amount runs out and assigning any
/// excess to the final month.
double reportEntryAmountForMonth(LedgerEntry entry, DateTime month) {
  final tuition = entry.tuitionDetails;
  final months = tuition != null && tuition.paidMonths.isNotEmpty
      ? tuition.paidMonths
      : entry.paymentFrequency == PaymentFrequency.recurring
      ? entry.recurringMonths
      : const <int>[];
  if (months.isEmpty) {
    return feeMonthKey(entry.createdAt) == feeMonthKey(month)
        ? entry.amount
        : 0;
  }
  final schedule =
      months
          .map((key) => feeMonthDate(key, fallbackYear: entry.createdAt.year))
          .map(feeMonthKey)
          .toSet()
          .toList()
        ..sort();
  final index = schedule.indexOf(feeMonthKey(month));
  if (index < 0) return 0;
  final rate =
      tuition?.tuitionPerMonth ??
      entry.monthlyAmount ??
      entry.amount / schedule.length;
  final remaining = entry.amount - rate * index;
  if (rate <= 0 || remaining <= 0) return 0;
  if (index == schedule.length - 1) return remaining;
  return remaining < rate ? remaining : rate;
}

class AuditEvent {
  const AuditEvent({
    required this.id,
    required this.actor,
    required this.action,
    required this.detail,
    required this.createdAt,
  });

  final String id;
  final String actor;
  final String action;
  final String detail;
  final DateTime createdAt;
}
