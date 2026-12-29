part of 'home_shell.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key, required this.repository});

  final FinanceRepository repository;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  LedgerEntryType selectedType = LedgerEntryType.expense;
  ReportPeriod selectedPeriod = ReportPeriod.month;
  DateTime selectedDay = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  int selectedYear = DateTime.now().year;
  String? selectedCategory;
  String? hoveredCategory;
  String? selectedCashCategory;
  String? hoveredCashCategory;

  @override
  Widget build(BuildContext context) {
    final reportEntries = widget.repository.reportEntriesForCurrentUser;
    final cashReceivedEntries = widget.repository.reportEntriesForCurrentUser;
    final availableYears = reportYears(reportEntries);
    if (!availableYears.contains(selectedYear)) {
      selectedYear = availableYears.first;
    }
    final rawItems = buildCategoryReport(
      reportEntries,
      repository: widget.repository,
      type: selectedType,
      period: selectedPeriod,
      selectedDay: selectedDay,
      selectedMonth: selectedMonth,
      selectedYear: selectedYear,
    );
    final items =
        rawItems
            .where((item) => item.isRestricted || item.visibleAmount > 0)
            .toList()
          ..sort((a, b) {
            if (a.isRestricted && b.isRestricted) return 0;
            if (a.isRestricted) return 1;
            if (b.isRestricted) return -1;
            return b.visibleAmount.compareTo(a.visibleAmount);
          });
    if (selectedCategory != null &&
        !items.any((item) => item.category == selectedCategory)) {
      selectedCategory = null;
    }
    if (hoveredCategory != null &&
        !items.any((item) => item.category == hoveredCategory)) {
      hoveredCategory = null;
    }
    final total = items.fold<double>(
      0,
      (sum, item) => sum + item.visibleAmount,
    );
    final activeCategory = hoveredCategory ?? selectedCategory;
    final rawCashItems = buildCashReceivedCategoryReport(
      cashReceivedEntries,
      repository: widget.repository,
      period: selectedPeriod,
      selectedDay: selectedDay,
      selectedMonth: selectedMonth,
      selectedYear: selectedYear,
    );
    final cashItems =
        rawCashItems.where((item) => item.visibleAmount > 0).toList()
          ..sort((a, b) => b.visibleAmount.compareTo(a.visibleAmount));
    if (selectedCashCategory != null &&
        !cashItems.any((item) => item.category == selectedCashCategory)) {
      selectedCashCategory = null;
    }
    if (hoveredCashCategory != null &&
        !cashItems.any((item) => item.category == hoveredCashCategory)) {
      hoveredCashCategory = null;
    }
    final cashTotal = cashItems.fold<double>(
      0,
      (sum, item) => sum + item.visibleAmount,
    );
    final activeCashCategory = hoveredCashCategory ?? selectedCashCategory;
    final revenueTableYear = switch (selectedPeriod) {
      ReportPeriod.day => selectedDay.year,
      ReportPeriod.month => selectedMonth.year,
      ReportPeriod.year => selectedYear,
    };
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SectionHeader(
          title: 'Category Reports',
          action: IconButton(
            tooltip: 'Refresh',
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
          ),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _EntryTypePicker(
              selected: selectedType,
              includeTransfer: false,
              onSelected: (value) => setState(() {
                selectedType = value;
                selectedCategory = null;
                selectedCashCategory = null;
              }),
            ),
            // Period tab strip
            Builder(
              builder: (context) {
                final scheme = Theme.of(context).colorScheme;
                return Container(
                  height: 40,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    border: Border.all(color: scheme.outlineVariant),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (p, label) in [
                        (ReportPeriod.day, 'Day'),
                        (ReportPeriod.month, 'Month'),
                        (ReportPeriod.year, 'Year'),
                      ])
                        GestureDetector(
                          onTap: () => setState(() {
                            selectedPeriod = p;
                            selectedCategory = null;
                            selectedCashCategory = null;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: selectedPeriod == p
                                  ? scheme.surface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(7),
                              boxShadow: selectedPeriod == p
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.06,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                label,
                                style:
                                    AppText.bodyMd(
                                      color: selectedPeriod == p
                                          ? scheme.primary
                                          : scheme.onSurfaceVariant,
                                    ).copyWith(
                                      fontWeight: selectedPeriod == p
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            // Date picker button
            Builder(
              builder: (context) {
                final scheme = Theme.of(context).colorScheme;
                final label = switch (selectedPeriod) {
                  ReportPeriod.day => shortDate(selectedDay),
                  ReportPeriod.month =>
                    '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
                  ReportPeriod.year => '$selectedYear',
                };
                return GestureDetector(
                  onTap: () async {
                    switch (selectedPeriod) {
                      case ReportPeriod.day:
                        await _chooseDay();
                      case ReportPeriod.month:
                        await _chooseMonth();
                      case ReportPeriod.year:
                        final result = await showDialog<int>(
                          context: context,
                          builder: (context) => _LedgerYearPicker(
                            initial: selectedYear,
                            years: availableYears,
                          ),
                        );
                        if (result != null) {
                          setState(() {
                            selectedYear = result;
                            selectedCategory = null;
                            selectedCashCategory = null;
                          });
                        }
                    }
                  },
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      border: Border.all(color: scheme.outlineVariant),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: AppText.bodyMd(
                            color: scheme.onSurface,
                          ).copyWith(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.expand_more_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(switch (selectedPeriod) {
          ReportPeriod.day => 'Showing ${shortDate(selectedDay)}',
          ReportPeriod.month =>
            'Showing ${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
          ReportPeriod.year => 'Showing full year $selectedYear',
        }, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Financials'),
        const SizedBox(height: 12),
        NetIncomeTrendReportCard.reports(
          entries: reportEntries,
          period: selectedPeriod,
          selectedDay: selectedDay,
          selectedMonth: selectedMonth,
          selectedYear: selectedYear,
          availableYears: availableYears,
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final mobileChart = ReportChartCard(
              title: 'Category Distribution',
              items: items,
              total: total,
              activeCategory: activeCategory,
              onCategoryHover: (category) =>
                  setState(() => hoveredCategory = category),
              onHoverExit: () => setState(() => hoveredCategory = null),
              onCategorySelected: (category) =>
                  setState(() => selectedCategory = category),
            );
            final table = CategoryBreakdownCard(
              title: 'Category Breakdown',
              items: items,
              total: total,
              activeCategory: activeCategory,
              onCategoryHover: (category) =>
                  setState(() => hoveredCategory = category),
              onHoverExit: () => setState(() => hoveredCategory = null),
              onCategorySelected: (category) =>
                  setState(() => selectedCategory = category),
            );
            if (constraints.maxWidth >= 760) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: ReportChartCard(
                      title: 'Category Distribution',
                      items: items,
                      total: total,
                      activeCategory: activeCategory,
                      onCategoryHover: (category) =>
                          setState(() => hoveredCategory = category),
                      onHoverExit: () => setState(() => hoveredCategory = null),
                      onCategorySelected: (category) =>
                          setState(() => selectedCategory = category),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: CategoryBreakdownCard(
                      title: 'Category Breakdown',
                      items: items,
                      total: total,
                      activeCategory: activeCategory,
                      onCategoryHover: (category) =>
                          setState(() => hoveredCategory = category),
                      onHoverExit: () => setState(() => hoveredCategory = null),
                      onCategorySelected: (category) =>
                          setState(() => selectedCategory = category),
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [mobileChart, const SizedBox(height: 12), table],
            );
          },
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final mobileChart = ReportChartCard(
              title: 'Cash Received by Category',
              items: cashItems,
              total: cashTotal,
              activeCategory: activeCashCategory,
              onCategoryHover: (category) =>
                  setState(() => hoveredCashCategory = category),
              onHoverExit: () => setState(() => hoveredCashCategory = null),
              onCategorySelected: (category) =>
                  setState(() => selectedCashCategory = category),
            );
            final table = CategoryBreakdownCard(
              title: 'Cash Received Breakdown',
              items: cashItems,
              total: cashTotal,
              activeCategory: activeCashCategory,
              onCategoryHover: (category) =>
                  setState(() => hoveredCashCategory = category),
              onHoverExit: () => setState(() => hoveredCashCategory = null),
              onCategorySelected: (category) =>
                  setState(() => selectedCashCategory = category),
            );
            if (constraints.maxWidth >= 760) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: mobileChart),
                  const SizedBox(width: 16),
                  Expanded(flex: 6, child: table),
                ],
              );
            }
            return Column(
              children: [mobileChart, const SizedBox(height: 12), table],
            );
          },
        ),
        const SizedBox(height: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              title: 'Monthly Revenue and Cash Received',
              action: Text(
                '$revenueTableYear',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            MonthlyRevenueTable(
              repository: widget.repository,
              year: revenueTableYear,
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _chooseDay() async {
    final result = await showDialog<DateTime>(
      context: context,
      builder: (context) => _LedgerDayPicker(initial: selectedDay),
    );
    if (result == null) return;
    setState(() {
      selectedDay = DateTime(result.year, result.month, result.day);
      selectedMonth = DateTime(result.year, result.month);
      selectedYear = result.year;
      selectedCategory = null;
      selectedCashCategory = null;
    });
  }

  Future<void> _chooseMonth() async {
    final result = await showDialog<DateTime>(
      context: context,
      builder: (context) => _LedgerMonthPicker(initial: selectedMonth),
    );
    if (result == null) return;
    setState(() {
      selectedMonth = result;
      selectedYear = result.year;
      selectedCategory = null;
      selectedCashCategory = null;
    });
  }
}

class MonthlyRevenueTable extends StatelessWidget {
  const MonthlyRevenueTable({
    super.key,
    required this.repository,
    required this.year,
  });

  final FinanceRepository repository;
  final int year;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final revenueEntries = repository.reportEntriesForCurrentUser;
    final cashReceivedEntries = repository.reportEntriesForCurrentUser;
    final rows = [
      for (var month = 1; month <= 12; month++)
        monthlyRevenueRow(
          revenueEntries,
          cashReceivedEntries,
          DateTime(year, month),
        ),
    ];
    final activeIndexes = [
      for (var index = 0; index < rows.length; index++)
        if (rows[index].revenue == null ||
            rows[index].cashReceived == null ||
            rows[index].revenue != 0 ||
            rows[index].cashReceived != 0)
          index,
    ];
    final visibleRows = activeIndexes.isEmpty
        ? rows
        : rows.sublist(activeIndexes.first, activeIndexes.last + 1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(3),
            2: FlexColumnWidth(3),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Month',
                    style: AppText.titleSm(color: scheme.onSurfaceVariant),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Revenue',
                      style: AppText.titleSm(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Cash Received',
                      style: AppText.titleSm(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ],
            ),
            for (var i = 0; i < visibleRows.length; i++)
              TableRow(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: i == visibleRows.length - 1
                          ? Colors.transparent
                          : scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      '${monthNames[visibleRows[i].month - 1]} ${visibleRows[i].period.year}',
                      style: AppText.bodyMd(
                        color: scheme.onSurface,
                      ).copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _MonthlyReportValue(
                        value: visibleRows[i].revenue,
                        style: AppText.bodyMd(
                          color: scheme.onSurface,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _MonthlyReportValue(
                        value: visibleRows[i].cashReceived,
                        style: AppText.bodyMd(
                          color: scheme.onSurface,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class MonthlyRevenueRow {
  const MonthlyRevenueRow({
    required this.period,
    required this.month,
    required this.revenue,
    required this.cashReceived,
  });

  final DateTime period;
  final int month;
  final double? revenue;
  final double? cashReceived;
}

MonthlyRevenueRow monthlyRevenueRow(
  List<LedgerEntry> revenueEntries,
  List<LedgerEntry> cashReceivedEntries,
  DateTime month,
) {
  final incomeEntries = revenueEntries
      .where((entry) => entry.type == LedgerEntryType.income)
      .toList(growable: false);
  return MonthlyRevenueRow(
    period: month,
    month: month.month,
    revenue: incomeEntries.fold<double>(
      0,
      (sum, entry) => sum + reportEntryAmountForMonth(entry, month),
    ),
    cashReceived: cashReceivedEntries
        .where(
          (entry) =>
              entry.type == LedgerEntryType.income &&
              entry.createdAt.year == month.year &&
              entry.createdAt.month == month.month,
        )
        .fold<double>(0, (sum, entry) => sum + entry.amount),
  );
}

class _MonthlyReportValue extends StatelessWidget {
  const _MonthlyReportValue({required this.value, this.style});

  final double? value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (value == null) return const _RestrictedValueBlock();
    return Text(money(value!), style: style);
  }
}
