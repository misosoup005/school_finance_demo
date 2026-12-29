part of 'home_shell.dart';

Future<void> exportLedgerExcel(
  BuildContext context,
  FinanceRepository repository,
) async {
  if (!repository.can(AppPermission.ledger)) {
    showErrorMessage(
      context,
      StateError('This demo role cannot export the ledger.'),
    );
    return;
  }
  final workbook = xlsx.Excel.createExcel();
  workbook.rename('Sheet1', 'Ledger');
  final sheet = workbook['Ledger'];
  sheet.appendRow([
    xlsx.TextCellValue('ID'),
    xlsx.TextCellValue('Date'),
    xlsx.TextCellValue('Type'),
    xlsx.TextCellValue('Student ID'),
    xlsx.TextCellValue('Category'),
    xlsx.TextCellValue('Description'),
    xlsx.TextCellValue('Amount'),
    xlsx.TextCellValue('Payment Type'),
    xlsx.TextCellValue('Due Date'),
    xlsx.TextCellValue('Voucher'),
    xlsx.TextCellValue('Posted By'),
  ]);
  for (final entry in repository.entries) {
    sheet.appendRow([
      xlsx.TextCellValue(entry.id),
      xlsx.TextCellValue(shortDateTime(entry.createdAt)),
      xlsx.TextCellValue(entry.type.name),
      xlsx.TextCellValue(entry.studentId ?? ''),
      xlsx.TextCellValue(entry.category),
      xlsx.TextCellValue(entry.description),
      xlsx.DoubleCellValue(entry.amount),
      xlsx.TextCellValue(entry.paymentFrequency.name),
      xlsx.TextCellValue(
        entry.dueDate == null ? '' : shortDate(entry.dueDate!),
      ),
      xlsx.TextCellValue(entry.voucherName),
      xlsx.TextCellValue(entry.createdBy),
    ]);
  }
  final bytes = workbook.encode();
  if (bytes == null) return;
  final path = await FilePicker.saveFile(
    dialogTitle: 'Export ledger to Excel',
    fileName: 'school-ledger-${shortDate(DateTime.now())}.xlsx',
    type: FileType.custom,
    allowedExtensions: const ['xlsx'],
    bytes: Uint8List.fromList(bytes),
    lockParentWindow: true,
  );

  if (context.mounted && path != null) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Exported to $path')));
  }
}

Future<void> downloadCsvTemplate(
  BuildContext context, {
  required String fileName,
  required String contents,
}) async {
  try {
    await FilePicker.saveFile(
      dialogTitle: 'Download CSV template',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: const ['csv'],
      bytes: Uint8List.fromList(utf8.encode(contents)),
      lockParentWindow: true,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$fileName download started.')));
    }
  } catch (error) {
    if (context.mounted) showErrorMessage(context, error);
  }
}

Future<void> importStudentsCsv(
  BuildContext context,
  FinanceRepository repository,
) async {
  try {
    if (!repository.can(AppPermission.manageStudents)) {
      throw StateError('This demo role cannot import students.');
    }
    final source = await _pickCsv();
    if (source == null) return;
    final rows = parseStudentCsv(
      source,
      existingStudentIds: repository.students.map((student) => student.id),
    );
    if (!context.mounted ||
        !await _confirmCsvImport(context, 'students', rows.length)) {
      return;
    }
    await _backupBeforeCsvImport(repository, 'students');
    if (!context.mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    _showCsvImportProgress(context, 'Importing students', rows.length);
    var imported = 0;
    try {
      for (final row in rows) {
        await repository.addStudent(
          studentId: row.studentId,
          name: row.name,
          grade: row.grade,
          monthlyTuition: row.monthlyTuition,
          guardianName: row.guardianName,
          phone: row.phone,
          discountPercent: row.discountPercent,
          isHostelResident: row.isHostelResident,
          monthlyHostelFee: row.monthlyHostelFee,
          dateOfBirth: row.dateOfBirth,
          address: row.address,
          remark: row.remark,
        );
        imported++;
      }
    } finally {
      navigator.pop();
    }
    if (context.mounted) _showCsvImportSuccess(context, 'students', imported);
  } on CsvImportException catch (error) {
    if (context.mounted) _showCsvValidationErrors(context, error.issues);
  } catch (error) {
    if (context.mounted) showErrorMessage(context, error);
  }
}

Future<void> importLedgerCsv(
  BuildContext context,
  FinanceRepository repository,
) async {
  try {
    if (!repository.can(AppPermission.createEntries)) {
      throw StateError('This demo role cannot import transactions.');
    }
    final source = await _pickCsv();
    if (source == null) return;
    final rows = _resolveLedgerCsvRows(repository, parseLedgerCsv(source));
    if (!context.mounted ||
        !await _confirmCsvImport(context, 'ledger entries', rows.length)) {
      return;
    }
    await _backupBeforeCsvImport(repository, 'ledger');
    if (!context.mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    _showCsvImportProgress(context, 'Importing ledger', rows.length);
    var imported = 0;
    try {
      for (final resolved in rows) {
        final row = resolved.row;
        final student = resolved.student;
        final tuition = row.tuitionPerMonth == null || student == null
            ? null
            : TuitionDetails(
                studentName: student.name,
                studentId: student.id,
                tuitionPerMonth: row.tuitionPerMonth!,
                paidMonths: [
                  for (final month in row.coveredMonths)
                    feeMonthKey(DateTime(row.date.year, month)),
                ],
                installmentType: row.installmentType,
                discountPercent: 0,
                feeType: row.feeType,
              );
        await repository.addEntry(
          type: row.type,
          accountId: resolved.account.id,
          targetAccountId: resolved.targetAccount?.id,
          category: resolved.category?.name ?? 'Transfer',
          description: row.description,
          amount: row.amount,
          studentId: student?.id,
          paymentFrequency: row.paymentFrequency,
          recurringMonths: row.coveredMonths,
          dueDate: row.dueDate,
          voucherName: row.voucherName,
          tuitionDetails: tuition,
          transactionDate: row.date,
        );
        imported++;
      }
    } finally {
      navigator.pop();
    }
    if (context.mounted) {
      _showCsvImportSuccess(context, 'ledger entries', imported);
    }
  } on CsvImportException catch (error) {
    if (context.mounted) _showCsvValidationErrors(context, error.issues);
  } catch (error) {
    if (context.mounted) showErrorMessage(context, error);
  }
}

Future<String?> _pickCsv() async {
  final result = await FilePicker.pickFiles(
    dialogTitle: 'Choose CSV file',
    type: FileType.custom,
    allowedExtensions: const ['csv'],
    withData: false,
    withReadStream: true,
    lockParentWindow: true,
  );
  final file = result?.files.single;
  if (file == null) return null;
  if (file.size > maxCsvImportBytes) {
    throw const CsvImportException(['Choose a CSV file under 2 MB.']);
  }
  final stream = file.readStream;
  if (stream == null) {
    throw const CsvImportException(['Could not read the selected CSV file.']);
  }
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in stream) {
    if (bytes.length + chunk.length > maxCsvImportBytes) {
      throw const CsvImportException(['Choose a CSV file under 2 MB.']);
    }
    bytes.add(chunk);
  }
  return utf8.decode(bytes.takeBytes(), allowMalformed: false);
}

Future<void> _backupBeforeCsvImport(
  FinanceRepository repository,
  String importType,
) async {
  // Only the administrator may export all records in a demo backup.
  if (!repository.canExportFullBackup) return;
  final now = DateTime.now();
  final timestamp = [
    now.year.toString().padLeft(4, '0'),
    now.month.toString().padLeft(2, '0'),
    now.day.toString().padLeft(2, '0'),
    now.hour.toString().padLeft(2, '0'),
    now.minute.toString().padLeft(2, '0'),
    now.second.toString().padLeft(2, '0'),
  ].join('');
  final backup = await repository.backupSnapshot();
  final bytes = Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent('  ').convert(backup)),
  );
  await FilePicker.saveFile(
    dialogTitle: 'Optional unencrypted demo backup before import',
    fileName: 'school-finance-before-$importType-import-$timestamp.json',
    type: FileType.custom,
    allowedExtensions: const ['json'],
    bytes: bytes,
    lockParentWindow: true,
  );
}

List<_ResolvedLedgerCsvRow> _resolveLedgerCsvRows(
  FinanceRepository repository,
  List<LedgerCsvRow> rows,
) {
  final issues = <String>[];
  final resolved = <_ResolvedLedgerCsvRow>[];
  final fingerprints = repository.entries
      .where((entry) => !entry.isRestricted)
      .map(_existingLedgerFingerprint)
      .toSet();

  for (final row in rows) {
    final account = _findAccount(repository.accounts, row.account);
    final target = row.targetAccount == null
        ? null
        : _findAccount(repository.accounts, row.targetAccount!);
    final category = row.type == LedgerEntryType.transfer
        ? null
        : _findCategory(repository.categories, row.category, row.type);
    final student = row.studentId == null
        ? null
        : repository.studentById(row.studentId!);

    if (!repository.canPostEntryType(row.type)) {
      issues.add(
        'Row ${row.line}: this demo role cannot post this transaction type.',
      );
    }
    if (account == null) {
      issues.add('Row ${row.line}: account "${row.account}" was not found.');
    }
    if (row.targetAccount != null && target == null) {
      issues.add(
        'Row ${row.line}: target account "${row.targetAccount}" was not found.',
      );
    }
    if (account != null && target?.id == account.id) {
      issues.add('Row ${row.line}: transfer accounts must be different.');
    }
    if (row.type != LedgerEntryType.transfer && category == null) {
      issues.add(
        'Row ${row.line}: ${row.type.name} category "${row.category}" was not found.',
      );
    } else if (category != null && !repository.canUseCategory(category)) {
      issues.add(
        'Row ${row.line}: you do not have access to category "${category.name}".',
      );
    }
    if (row.studentId != null && student == null) {
      issues.add('Row ${row.line}: student ID ${row.studentId} was not found.');
    }
    if (account == null ||
        (row.type == LedgerEntryType.transfer && target == null) ||
        (row.type != LedgerEntryType.transfer && category == null) ||
        (row.studentId != null && student == null)) {
      continue;
    }

    final item = _ResolvedLedgerCsvRow(
      row: row,
      account: account,
      targetAccount: target,
      category: category,
      student: student,
    );
    final fingerprint = item.fingerprint;
    if (!fingerprints.add(fingerprint)) {
      issues.add(
        'Row ${row.line}: this transaction already exists or is duplicated in the file.',
      );
      continue;
    }
    resolved.add(item);
  }
  if (issues.isNotEmpty) throw CsvImportException(issues);
  return resolved;
}

SchoolAccount? _findAccount(List<SchoolAccount> accounts, String value) {
  final target = value.trim().toLowerCase();
  for (final account in accounts) {
    if (account.id.toLowerCase() == target ||
        account.name.toLowerCase() == target) {
      return account;
    }
  }
  return null;
}

FinanceCategory? _findCategory(
  List<FinanceCategory> categories,
  String name,
  LedgerEntryType type,
) {
  final target = name.trim().toLowerCase();
  for (final category in categories) {
    if (category.type == type &&
        (category.id.toLowerCase() == target ||
            category.name.toLowerCase() == target)) {
      return category;
    }
  }
  return null;
}

String _existingLedgerFingerprint(LedgerEntry entry) => _ledgerFingerprint(
  date: entry.createdAt,
  type: entry.type,
  accountId: entry.accountId,
  targetAccountId: entry.targetAccountId,
  category: entry.category,
  description: entry.description,
  amount: entry.amount,
  studentId: entry.studentId,
  frequency: entry.paymentFrequency,
  months: entry.recurringMonths,
  dueDate: entry.dueDate,
  voucherName: entry.voucherName,
  tuitionPerMonth: entry.tuitionDetails?.tuitionPerMonth,
  feeType: entry.tuitionDetails?.feeType,
);

String _ledgerFingerprint({
  required DateTime date,
  required LedgerEntryType type,
  required String accountId,
  required String? targetAccountId,
  required String category,
  required String description,
  required double amount,
  required String? studentId,
  required PaymentFrequency frequency,
  required List<int> months,
  required DateTime? dueDate,
  required String voucherName,
  required double? tuitionPerMonth,
  required StudentFeeType? feeType,
}) {
  final sortedMonths = [...months]..sort();
  String normalized(String? value) => value?.trim().toLowerCase() ?? '';
  return [
    shortDate(date),
    type.name,
    normalized(accountId),
    normalized(targetAccountId),
    normalized(category),
    normalized(description),
    amount.toStringAsFixed(2),
    normalized(studentId),
    frequency.name,
    sortedMonths.join(';'),
    dueDate == null ? '' : shortDate(dueDate),
    normalized(voucherName),
    tuitionPerMonth?.toStringAsFixed(2) ?? '',
    feeType?.name ?? '',
  ].join('|');
}

class _ResolvedLedgerCsvRow {
  const _ResolvedLedgerCsvRow({
    required this.row,
    required this.account,
    required this.targetAccount,
    required this.category,
    required this.student,
  });

  final LedgerCsvRow row;
  final SchoolAccount account;
  final SchoolAccount? targetAccount;
  final FinanceCategory? category;
  final Student? student;

  String get fingerprint => _ledgerFingerprint(
    date: row.date,
    type: row.type,
    accountId: account.id,
    targetAccountId: targetAccount?.id,
    category: category?.name ?? 'Transfer',
    description: row.description,
    amount: row.amount,
    studentId: student?.id,
    frequency: row.paymentFrequency,
    months: row.coveredMonths,
    dueDate: row.dueDate,
    voucherName: row.voucherName,
    tuitionPerMonth: row.tuitionPerMonth,
    feeType: row.tuitionPerMonth == null ? null : row.feeType,
  );
}

Future<bool> _confirmCsvImport(
  BuildContext context,
  String label,
  int count,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm CSV Import'),
          content: Text(
            '$count $label passed validation. Existing records and duplicate rows were checked. Import them now?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Import'),
            ),
          ],
        ),
      ) ??
      false;
}

void _showCsvImportProgress(BuildContext context, String title, int count) {
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(title),
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 18),
              Expanded(child: Text('Saving $count validated rows...')),
            ],
          ),
        ),
      ),
    ),
  );
}

void _showCsvImportSuccess(BuildContext context, String label, int count) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Imported $count $label successfully.'),
      backgroundColor: const Color(0xff1f8f4e),
    ),
  );
}

void _showCsvValidationErrors(BuildContext context, List<String> issues) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('CSV Needs Attention'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: SelectableText(issues.take(100).join('\n')),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Future<void> backupDatabase(
  BuildContext context,
  FinanceRepository repository,
) async {
  try {
    if (!repository.canExportFullBackup) {
      throw StateError('Only the demo administrator can export all records.');
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export fictional demo records?'),
        content: const Text(
          'This JSON file is not encrypted. Never enter or export real school or personal data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Export'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final backup = await repository.backupSnapshot();
    final bytes = Uint8List.fromList(
      utf8.encode(const JsonEncoder.withIndent('  ').convert(backup)),
    );
    final path = await FilePicker.saveFile(
      dialogTitle: 'Export demo data',
      fileName: 'school-finance-backup-${shortDate(DateTime.now())}.json',
      type: FileType.custom,
      allowedExtensions: const ['json'],
      bytes: bytes,
      lockParentWindow: true,
    );

    if (context.mounted && path != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Backup saved to $path')));
    }
  } catch (error) {
    if (context.mounted) showErrorMessage(context, error);
  }
}
