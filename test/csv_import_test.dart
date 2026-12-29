import 'package:flutter_test/flutter_test.dart';
import 'package:school_finance_app/src/data/csv_import.dart';
import 'package:school_finance_app/src/models/finance_models.dart';

void main() {
  test('student template parses into a valid student row', () {
    final rows = parseStudentCsv(studentCsvTemplate());

    expect(rows, hasLength(1));
    expect(rows.single.studentId, 'DEMO-901');
    expect(rows.single.monthlyTuition, 1200000);
    expect(rows.single.isHostelResident, isFalse);
  });

  test('student import rejects IDs that already exist', () {
    expect(
      () => parseStudentCsv(
        studentCsvTemplate(),
        existingStudentIds: const ['demo-901'],
      ),
      throwsA(
        isA<CsvImportException>().having(
          (error) => error.issues.join(' '),
          'issues',
          contains('already exists'),
        ),
      ),
    );
  });

  test('student import rejects duplicate IDs inside the CSV', () {
    final duplicate =
        '${studentCsvTemplate().trimRight()}\r\n'
        'DEMO-901,Another Student,Grade 2,1200000,0,,,false,0,,,\r\n';

    expect(
      () => parseStudentCsv(duplicate),
      throwsA(
        isA<CsvImportException>().having(
          (error) => error.issues.join(' '),
          'issues',
          contains('duplicated in this file'),
        ),
      ),
    );
  });

  test('ledger template parses recurring tuition months', () {
    final rows = parseLedgerCsv(ledgerCsvTemplate());

    expect(rows, hasLength(1));
    expect(rows.single.type, LedgerEntryType.income);
    expect(rows.single.paymentFrequency, PaymentFrequency.recurring);
    expect(rows.single.coveredMonths, [6, 7]);
    expect(rows.single.tuitionPerMonth, 600000);
  });

  test('ledger import allows recurring tuition without covered months', () {
    final rows = parseLedgerCsv(
      ledgerCsvTemplate().replaceFirst('June;July', ''),
    );

    expect(rows, hasLength(1));
    expect(rows.single.paymentFrequency, PaymentFrequency.recurring);
    expect(rows.single.coveredMonths, isEmpty);
    expect(rows.single.tuitionPerMonth, 600000);
  });

  test('ledger import defaults a blank payment frequency to one time', () {
    final rows = parseLedgerCsv(
      ledgerCsvTemplate().replaceFirst(',recurring,June;July,', ',,,'),
    );

    expect(rows, hasLength(1));
    expect(rows.single.paymentFrequency, PaymentFrequency.oneTime);
    expect(rows.single.coveredMonths, isEmpty);
  });

  test('ledger import defaults a blank installment type to monthly', () {
    final rows = parseLedgerCsv(
      ledgerCsvTemplate().replaceFirst(',monthly,0,tuition', ',,0,tuition'),
    );

    expect(rows, hasLength(1));
    expect(rows.single.installmentType, TuitionInstallmentType.monthly);
  });

  test('ledger import allows optional columns to be omitted', () {
    final lines = ledgerCsvTemplate().trimRight().split('\r\n');
    final headers = lines.first.split(',');
    final values = lines.last.split(',');
    for (final column in [
      'covered_months',
      'payment_frequency',
      'installment_type',
    ]) {
      final index = headers.indexOf(column);
      headers.removeAt(index);
      values.removeAt(index);
    }

    final rows = parseLedgerCsv(
      '${headers.join(',')}\r\n${values.join(',')}\r\n',
    );

    expect(rows, hasLength(1));
    expect(rows.single.paymentFrequency, PaymentFrequency.oneTime);
    expect(rows.single.coveredMonths, isEmpty);
    expect(rows.single.installmentType, TuitionInstallmentType.monthly);
  });

  test('ledger CSV accepts investment and refund types', () {
    final header = ledgerCsvTemplate().split('\r\n').first;
    final rows = parseLedgerCsv(
      '$header\r\n'
      '2026-06-19,investment,Main Cash Box,,Investments,Capital contribution,500000,,one_time,,,,,,,\r\n'
      '2026-06-20,refund,Main Cash Box,,Refunds,Fee refund,50000,,one_time,,,,,,,\r\n',
    );

    expect(rows.map((row) => row.type), [
      LedgerEntryType.investment,
      LedgerEntryType.refund,
    ]);
  });

  test('ledger import preserves Burmese UTF-8 descriptions', () {
    const burmese = 'ကျောင်းလခ';
    final rows = parseLedgerCsv(
      ledgerCsvTemplate().replaceFirst('June tuition payment', burmese),
    );

    expect(rows, hasLength(1));
    expect(rows.single.description, burmese);
  });
}
