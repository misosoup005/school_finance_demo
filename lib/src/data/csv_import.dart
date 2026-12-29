import 'dart:convert';

import 'package:csv/csv.dart';

import '../models/finance_models.dart';

const maxCsvImportBytes = 2 * 1024 * 1024;
const maxCsvImportRows = 5000;

const studentCsvHeaders = [
  'student_id',
  'name',
  'grade',
  'monthly_tuition',
  'discount_percent',
  'guardian_name',
  'phone',
  'is_hostel_resident',
  'monthly_hostel_fee',
  'date_of_birth',
  'address',
  'remark',
];

const ledgerCsvHeaders = [
  'date',
  'type',
  'account',
  'target_account',
  'category',
  'description',
  'amount',
  'student_id',
  'payment_frequency',
  'covered_months',
  'due_date',
  'voucher_name',
  'tuition_per_month',
  'installment_type',
  'discount_percent',
  'fee_type',
];

const ledgerCsvRequiredHeaders = [
  'date',
  'type',
  'account',
  'target_account',
  'category',
  'description',
  'amount',
  'student_id',
  'due_date',
  'voucher_name',
  'tuition_per_month',
  'discount_percent',
  'fee_type',
];

String studentCsvTemplate() => const ListToCsvConverter(eol: '\r\n').convert([
  studentCsvHeaders,
  [
    'DEMO-901',
    'Student Name',
    'Grade 1',
    '1200000',
    '0',
    'Guardian Name',
    '',
    'false',
    '0',
    '2018-01-31',
    '',
    '',
  ],
]);

String ledgerCsvTemplate() => const ListToCsvConverter(eol: '\r\n').convert([
  ledgerCsvHeaders,
  [
    '2026-06-19',
    'income',
    'Main Cash Box',
    '',
    'Tuition Fees',
    'June tuition payment',
    '1200000',
    'DEMO-901',
    'recurring',
    'June;July',
    '',
    '',
    '600000',
    'monthly',
    '0',
    'tuition',
  ],
]);

class CsvImportException implements Exception {
  const CsvImportException(this.issues);

  final List<String> issues;

  @override
  String toString() => issues.join('\n');
}

class StudentCsvRow {
  const StudentCsvRow({
    required this.line,
    required this.studentId,
    required this.name,
    required this.grade,
    required this.monthlyTuition,
    required this.discountPercent,
    required this.guardianName,
    required this.phone,
    required this.isHostelResident,
    required this.monthlyHostelFee,
    required this.dateOfBirth,
    required this.address,
    required this.remark,
  });

  final int line;
  final String studentId;
  final String name;
  final String grade;
  final double monthlyTuition;
  final double discountPercent;
  final String guardianName;
  final String phone;
  final bool isHostelResident;
  final double monthlyHostelFee;
  final DateTime? dateOfBirth;
  final String address;
  final String remark;
}

class LedgerCsvRow {
  const LedgerCsvRow({
    required this.line,
    required this.date,
    required this.type,
    required this.account,
    required this.targetAccount,
    required this.category,
    required this.description,
    required this.amount,
    required this.studentId,
    required this.paymentFrequency,
    required this.coveredMonths,
    required this.dueDate,
    required this.voucherName,
    required this.tuitionPerMonth,
    required this.installmentType,
    required this.discountPercent,
    required this.feeType,
  });

  final int line;
  final DateTime date;
  final LedgerEntryType type;
  final String account;
  final String? targetAccount;
  final String category;
  final String description;
  final double amount;
  final String? studentId;
  final PaymentFrequency paymentFrequency;
  final List<int> coveredMonths;
  final DateTime? dueDate;
  final String voucherName;
  final double? tuitionPerMonth;
  final TuitionInstallmentType installmentType;
  final double? discountPercent;
  final StudentFeeType feeType;
}

List<StudentCsvRow> parseStudentCsv(
  String source, {
  Iterable<String> existingStudentIds = const [],
}) {
  final table = _CsvTable.parse(source, studentCsvHeaders);
  final issues = <String>[];
  final rows = <StudentCsvRow>[];
  final knownIds = existingStudentIds.map(_normalize).toSet();
  final fileIds = <String>{};

  for (final row in table.rows) {
    final studentId = row.value('student_id');
    final name = row.value('name');
    final grade = row.value('grade');
    final monthlyTuition = _positiveNumber(
      row.value('monthly_tuition'),
      row.line,
      'monthly_tuition',
      issues,
      allowZero: true,
    );
    final discount = _percentage(
      row.value('discount_percent'),
      row.line,
      'discount_percent',
      issues,
    );
    final hostelFee = _positiveNumber(
      row.value('monthly_hostel_fee'),
      row.line,
      'monthly_hostel_fee',
      issues,
      allowZero: true,
      emptyValue: 0,
    );
    final hostelResident = _boolean(
      row.value('is_hostel_resident'),
      row.line,
      'is_hostel_resident',
      issues,
    );
    final dateOfBirth = _optionalDate(
      row.value('date_of_birth'),
      row.line,
      'date_of_birth',
      issues,
    );

    for (final field in {
      'student_id': studentId,
      'name': name,
      'grade': grade,
    }.entries) {
      if (field.value.isEmpty) {
        issues.add('Row ${row.line}: ${field.key} is required.');
      }
    }
    final normalizedId = _normalize(studentId);
    if (normalizedId.isNotEmpty && knownIds.contains(normalizedId)) {
      issues.add('Row ${row.line}: student ID $studentId already exists.');
    }
    if (normalizedId.isNotEmpty && !fileIds.add(normalizedId)) {
      issues.add(
        'Row ${row.line}: student ID $studentId is duplicated in this file.',
      );
    }
    if (hostelResident == false && (hostelFee ?? 0) > 0) {
      issues.add(
        'Row ${row.line}: monthly_hostel_fee requires is_hostel_resident=true.',
      );
    }

    if (studentId.isNotEmpty &&
        name.isNotEmpty &&
        grade.isNotEmpty &&
        monthlyTuition != null &&
        discount != null &&
        hostelFee != null &&
        hostelResident != null) {
      rows.add(
        StudentCsvRow(
          line: row.line,
          studentId: studentId,
          name: name,
          grade: grade,
          monthlyTuition: monthlyTuition,
          discountPercent: discount,
          guardianName: row.value('guardian_name'),
          phone: row.value('phone'),
          isHostelResident: hostelResident,
          monthlyHostelFee: hostelResident ? hostelFee : 0,
          dateOfBirth: dateOfBirth,
          address: row.value('address'),
          remark: row.value('remark'),
        ),
      );
    }
  }
  _finishValidation(rows, issues, 'student');
  return rows;
}

List<LedgerCsvRow> parseLedgerCsv(String source) {
  final table = _CsvTable.parse(source, ledgerCsvRequiredHeaders);
  final issues = <String>[];
  final rows = <LedgerCsvRow>[];
  for (final row in table.rows) {
    final date = _requiredDate(row.value('date'), row.line, 'date', issues);
    final type = _entryType(row.value('type'), row.line, issues);
    final account = row.value('account');
    final category = row.value('category');
    final description = row.value('description');
    final amount = _positiveNumber(
      row.value('amount'),
      row.line,
      'amount',
      issues,
    );
    final frequency = _paymentFrequency(
      row.value('payment_frequency'),
      row.line,
      issues,
    );
    final months = _months(row.value('covered_months'), row.line, issues);
    final dueDate = _optionalDate(
      row.value('due_date'),
      row.line,
      'due_date',
      issues,
    );
    final tuitionPerMonth = _optionalPositiveNumber(
      row.value('tuition_per_month'),
      row.line,
      'tuition_per_month',
      issues,
    );
    final installment = _installmentType(
      row.value('installment_type'),
      row.line,
      issues,
    );
    final discount = _optionalPercentage(
      row.value('discount_percent'),
      row.line,
      'discount_percent',
      issues,
    );
    final feeType = _studentFeeType(row.value('fee_type'), row.line, issues);
    final studentId = row.value('student_id');

    if (account.isEmpty) issues.add('Row ${row.line}: account is required.');
    if (category.isEmpty && type != LedgerEntryType.transfer) {
      issues.add('Row ${row.line}: category is required.');
    }
    if (description.isEmpty) {
      issues.add('Row ${row.line}: description is required.');
    }
    if (type == LedgerEntryType.transfer &&
        row.value('target_account').isEmpty) {
      issues.add('Row ${row.line}: target_account is required for a transfer.');
    }
    if (tuitionPerMonth != null && studentId.isEmpty) {
      issues.add('Row ${row.line}: tuition_per_month requires student_id.');
    }

    if (date != null &&
        type != null &&
        account.isNotEmpty &&
        description.isNotEmpty &&
        amount != null &&
        frequency != null &&
        installment != null &&
        feeType != null) {
      rows.add(
        LedgerCsvRow(
          line: row.line,
          date: date,
          type: type,
          account: account,
          targetAccount: _nullable(row.value('target_account')),
          category: category,
          description: description,
          amount: amount,
          studentId: _nullable(studentId),
          paymentFrequency: frequency,
          coveredMonths: months,
          dueDate: dueDate,
          voucherName: _nullable(row.value('voucher_name')) ?? '',
          tuitionPerMonth: tuitionPerMonth,
          installmentType: installment,
          discountPercent: discount,
          feeType: feeType,
        ),
      );
    }
  }
  _finishValidation(rows, issues, 'ledger');
  return rows;
}

class _CsvTable {
  const _CsvTable(this.rows);

  final List<_CsvRow> rows;

  static _CsvTable parse(String source, List<String> requiredHeaders) {
    if (source.length > maxCsvImportBytes ||
        utf8.encode(source).length > maxCsvImportBytes) {
      throw const CsvImportException(['CSV file exceeds the 2 MB demo limit.']);
    }
    final normalized = source
        .replaceFirst('\ufeff', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    late final List<List<dynamic>> raw;
    try {
      raw = const CsvToListConverter(
        eol: '\n',
        shouldParseNumbers: false,
        allowInvalid: false,
        convertEmptyTo: '',
      ).convert(normalized);
    } on FormatException catch (error) {
      throw CsvImportException([
        'The CSV formatting is invalid: ${error.message}',
      ]);
    }
    if (raw.isEmpty) throw const CsvImportException(['The CSV file is empty.']);
    if (raw.length > maxCsvImportRows + 1) {
      throw const CsvImportException(['CSV exceeds the 5,000-row demo limit.']);
    }
    final headers = raw.first
        .map((value) => _normalize(value.toString()))
        .toList();
    final missing = requiredHeaders
        .where((header) => !headers.contains(header))
        .toList();
    if (missing.isNotEmpty) {
      throw CsvImportException(['Missing columns: ${missing.join(', ')}.']);
    }
    final rows = <_CsvRow>[];
    for (var index = 1; index < raw.length; index++) {
      final values = raw[index]
          .map((value) => value.toString().trim())
          .toList();
      if (values.every((value) => value.isEmpty)) continue;
      rows.add(_CsvRow(index + 1, headers, values));
    }
    return _CsvTable(rows);
  }
}

class _CsvRow {
  const _CsvRow(this.line, this.headers, this.values);

  final int line;
  final List<String> headers;
  final List<String> values;

  String value(String name) {
    final index = headers.indexOf(name);
    return index < 0 || index >= values.length ? '' : values[index].trim();
  }
}

void _finishValidation(List<Object> rows, List<String> issues, String label) {
  if (rows.isEmpty && issues.isEmpty) {
    issues.add('The CSV has no $label data rows.');
  }
  if (issues.isNotEmpty) throw CsvImportException(issues);
}

String _normalize(String value) =>
    value.trim().toLowerCase().replaceAll(' ', '_');
String? _nullable(String value) => value.trim().isEmpty ? null : value.trim();

double? _positiveNumber(
  String value,
  int line,
  String field,
  List<String> issues, {
  bool allowZero = false,
  double? emptyValue,
}) {
  if (value.trim().isEmpty && emptyValue != null) return emptyValue;
  final parsed = double.tryParse(value.replaceAll(',', '').trim());
  if (parsed == null ||
      !parsed.isFinite ||
      (allowZero ? parsed < 0 : parsed <= 0)) {
    issues.add(
      'Row $line: $field must be ${allowZero ? 'zero or greater' : 'greater than zero'}.',
    );
    return null;
  }
  return parsed;
}

double? _optionalPositiveNumber(
  String value,
  int line,
  String field,
  List<String> issues,
) => value.trim().isEmpty ? null : _positiveNumber(value, line, field, issues);

double? _percentage(String value, int line, String field, List<String> issues) {
  if (value.trim().isEmpty) return 0;
  final parsed = double.tryParse(value.trim());
  if (parsed == null || !parsed.isFinite || parsed < 0 || parsed > 100) {
    issues.add('Row $line: $field must be between 0 and 100.');
    return null;
  }
  return parsed;
}

double? _optionalPercentage(
  String value,
  int line,
  String field,
  List<String> issues,
) {
  if (value.trim().isEmpty) return null;
  return _percentage(value, line, field, issues);
}

bool? _boolean(String value, int line, String field, List<String> issues) {
  if (value.trim().isEmpty) return false;
  switch (_normalize(value)) {
    case 'true':
    case 'yes':
    case '1':
      return true;
    case 'false':
    case 'no':
    case '0':
      return false;
  }
  issues.add('Row $line: $field must be true or false.');
  return null;
}

DateTime? _requiredDate(
  String value,
  int line,
  String field,
  List<String> issues,
) {
  if (value.trim().isEmpty) {
    issues.add('Row $line: $field is required.');
    return null;
  }
  return _optionalDate(value, line, field, issues);
}

DateTime? _optionalDate(
  String value,
  int line,
  String field,
  List<String> issues,
) {
  if (value.trim().isEmpty) return null;
  final parsed = DateTime.tryParse(value.trim());
  if (parsed == null) issues.add('Row $line: $field must use YYYY-MM-DD.');
  return parsed;
}

LedgerEntryType? _entryType(String value, int line, List<String> issues) {
  switch (_normalize(value)) {
    case 'income':
      return LedgerEntryType.income;
    case 'expense':
      return LedgerEntryType.expense;
    case 'investment':
      return LedgerEntryType.investment;
    case 'refund':
      return LedgerEntryType.refund;
    case 'transfer':
      return LedgerEntryType.transfer;
  }
  issues.add(
    'Row $line: type must be income, expense, investment, refund, or transfer.',
  );
  return null;
}

PaymentFrequency? _paymentFrequency(
  String value,
  int line,
  List<String> issues,
) {
  switch (_normalize(value.isEmpty ? 'one_time' : value)) {
    case 'one_time':
    case 'onetime':
      return PaymentFrequency.oneTime;
    case 'recurring':
      return PaymentFrequency.recurring;
  }
  issues.add('Row $line: payment_frequency must be one_time or recurring.');
  return null;
}

TuitionInstallmentType? _installmentType(
  String value,
  int line,
  List<String> issues,
) {
  switch (_normalize(value.isEmpty ? 'monthly' : value)) {
    case 'monthly':
      return TuitionInstallmentType.monthly;
    case 'quarterly':
      return TuitionInstallmentType.quarterly;
    case 'pay_half':
    case 'payhalf':
      return TuitionInstallmentType.payHalf;
  }
  issues.add(
    'Row $line: installment_type must be monthly, quarterly, or pay_half.',
  );
  return null;
}

StudentFeeType? _studentFeeType(String value, int line, List<String> issues) {
  switch (_normalize(value.isEmpty ? 'tuition' : value)) {
    case 'tuition':
      return StudentFeeType.tuition;
    case 'hostel':
      return StudentFeeType.hostel;
  }
  issues.add('Row $line: fee_type must be tuition or hostel.');
  return null;
}

List<int> _months(String value, int line, List<String> issues) {
  if (value.trim().isEmpty) return const [];
  const names = {
    'january': 1,
    'february': 2,
    'march': 3,
    'april': 4,
    'may': 5,
    'june': 6,
    'july': 7,
    'august': 8,
    'september': 9,
    'october': 10,
    'november': 11,
    'december': 12,
  };
  final result = <int>[];
  for (final token in value.split(RegExp(r'[;|]'))) {
    final normalized = token.trim().toLowerCase();
    final month = int.tryParse(normalized) ?? names[normalized];
    if (month == null || month < 1 || month > 12) {
      issues.add(
        'Row $line: covered_months contains invalid month "${token.trim()}".',
      );
      continue;
    }
    if (!result.contains(month)) result.add(month);
  }
  return result;
}
