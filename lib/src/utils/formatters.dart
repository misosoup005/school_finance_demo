import '../models/finance_models.dart';

String money(double value) {
  final sign = value < 0 ? '-' : '';
  final digits = value.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) {
      buffer.write(',');
    }
  }
  return '$sign$buffer MMK';
}

String shortDate(DateTime value) {
  return '${value.year}-${_two(value.month)}-${_two(value.day)}';
}

String shortDateTime(DateTime value) {
  return '${shortDate(value)} ${_two(value.hour)}:${_two(value.minute)}';
}

String accountName(String accountId, List<SchoolAccount> accounts) {
  return accounts
      .firstWhere(
        (account) => account.id == accountId,
        orElse: () => const SchoolAccount(
          id: 'unknown',
          name: 'Unknown account',
          kind: 'Unknown',
          balance: 0,
          iconKey: 'cash',
        ),
      )
      .name;
}

String _two(int value) => value.toString().padLeft(2, '0');
