import 'package:flutter/material.dart';

const colorIncome = Color(0xff16a34a);
const colorIncomeSubtleLight = Color(0xffdcfce7);
const colorIncomeSubtleDark = Color(0x2916a34a);
const colorExpense = Color(0xffdc2626);
const colorExpenseSubtleLight = Color(0xfffee2e2);
const colorExpenseSubtleDark = Color(0x29dc2626);
const colorWarning = Color(0xffd97706);

class AppText {
  AppText._();

  static TextStyle displayLg({Color? color}) => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: color,
  );

  static TextStyle displaySm({Color? color}) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: color,
  );

  static TextStyle titleLg({Color? color}) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: color,
  );

  static TextStyle titleMd({Color? color}) =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color);

  static TextStyle titleSm({Color? color}) =>
      TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color);

  static TextStyle bodyLg({Color? color}) =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: color);

  static TextStyle bodyMd({Color? color}) =>
      TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: color);

  static TextStyle bodySm({Color? color}) =>
      TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: color);

  static TextStyle caption({Color? color}) =>
      TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: color);

  static TextStyle micro({Color? color}) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: color,
  );
}
