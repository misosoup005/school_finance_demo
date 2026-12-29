import 'dart:async';

import 'package:flutter/material.dart';

import 'data/finance_repository.dart';
import 'features/home_shell.dart';
import 'utils/app_style.dart';
import 'utils/theme_preference.dart';

class SchoolFinanceApp extends StatefulWidget {
  const SchoolFinanceApp({super.key});

  @override
  State<SchoolFinanceApp> createState() => _SchoolFinanceAppState();
}

class _SchoolFinanceAppState extends State<SchoolFinanceApp> {
  final repository = FinanceRepository.demo();
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    unawaited(_loadThemePreference());
  }

  Future<void> _loadThemePreference() async {
    final darkMode = await loadDarkModePreference();
    if (!mounted) return;
    setState(() => _themeMode = darkMode ? ThemeMode.dark : ThemeMode.light);
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    unawaited(saveDarkModePreference(mode == ThemeMode.dark));
  }

  @override
  void dispose() {
    repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Alderwick Academy • Finance',
      theme: schoolFinanceTheme(Brightness.light),
      darkTheme: schoolFinanceTheme(Brightness.dark),
      themeMode: _themeMode,
      home: HomeShell(
        repository: repository,
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}

ThemeData schoolFinanceTheme(Brightness brightness) {
  const appFontFamily = 'Roboto';
  const primary = Color(0xff116458);
  const primaryDark = Color(0xff55cbb4);
  final isDark = brightness == Brightness.dark;

  final p = isDark ? primaryDark : primary;
  final scaffold = isDark ? const Color(0xff111111) : const Color(0xfff7f8fa);
  final surface = isDark ? const Color(0xff1c1c1e) : Colors.white;
  final surfaceRaised = isDark
      ? const Color(0xff27272a)
      : const Color(0xfff4f4f5);
  final border = isDark ? const Color(0xff3f3f46) : const Color(0xffe4e4e7);
  final borderStrong = isDark
      ? const Color(0xff52525b)
      : const Color(0xffd4d4d8);
  final textPrimary = isDark
      ? const Color(0xfffafafa)
      : const Color(0xff0f172a);
  final textSecondary = isDark
      ? const Color(0xffa1a1aa)
      : const Color(0xff6b7280);

  final appText = (isDark ? ThemeData.dark() : ThemeData.light()).textTheme
      .apply(
        fontFamily: appFontFamily,
        bodyColor: textPrimary,
        displayColor: textPrimary,
      );

  final scheme =
      ColorScheme.fromSeed(
        seedColor: p,
        brightness: brightness,
        surface: surface,
      ).copyWith(
        primary: p,
        onPrimary: Colors.white,
        secondary: colorWarning,
        tertiary: colorIncome,
        error: colorExpense,
        surfaceContainerLowest: surface,
        surfaceContainerLow: surfaceRaised,
        outline: borderStrong,
        outlineVariant: border,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffold,
    fontFamily: appFontFamily,
    fontFamilyFallback: const ['NotoSansMyanmar'],
    textTheme: appText,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      backgroundColor: surface,
      foregroundColor: textPrimary,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: appFontFamily,
        color: textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: border),
      ),
      shadowColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? surfaceRaised : surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      labelStyle: TextStyle(color: textSecondary, fontSize: 12),
      hintStyle: TextStyle(
        color: textSecondary.withValues(alpha: 0.6),
        fontSize: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: p, width: 1.5),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: colorExpense),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: colorExpense, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontFamily: appFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: borderStrong),
        textStyle: const TextStyle(
          fontFamily: appFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        foregroundColor: textSecondary,
        textStyle: const TextStyle(
          fontFamily: appFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontFamily: appFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      height: 64,
      backgroundColor: isDark
          ? const Color(0xff1c1c1e).withValues(alpha: 0.92)
          : Colors.white.withValues(alpha: 0.95),
      indicatorColor: p.withValues(alpha: isDark ? 0.2 : 0.12),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: appFontFamily,
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? p : textSecondary,
        ),
      ),
    ),
    dataTableTheme: DataTableThemeData(
      headingTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textSecondary,
      ),
      dataTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 13,
        color: textPrimary,
      ),
    ),
    dividerTheme: DividerThemeData(color: border, thickness: 1),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: const TextStyle(
        fontFamily: appFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    ),
  );
}
