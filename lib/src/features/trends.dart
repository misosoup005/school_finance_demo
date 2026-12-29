part of 'home_shell.dart';

class ExpenseKpiPieCard extends StatefulWidget {
  const ExpenseKpiPieCard({
    super.key,
    required this.total,
    required this.items,
  });

  final double total;
  final List<(String, double)> items;

  @override
  State<ExpenseKpiPieCard> createState() => _ExpenseKpiPieCardState();
}

class _ExpenseKpiPieCardState extends State<ExpenseKpiPieCard> {
  String? hoveredCategory;

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xff0175c2),
      Color(0xff8b5cf6),
      Color(0xfff59e0b),
      Color(0xffec4899),
      Color(0xff10b981),
      Color(0xff6b7280),
    ];
    final categoryTotal = widget.items.fold<double>(
      0,
      (sum, item) => sum + item.$2,
    );
    final displayItems = [
      ...widget.items,
      if (widget.total > categoryTotal)
        ('Other Expenses', widget.total - categoryTotal),
    ];
    final reportItems = [
      for (var i = 0; i < displayItems.length; i++)
        CategoryReportItem(
          category: displayItems[i].$1,
          amount: displayItems[i].$2,
          color: colors[i % colors.length],
        ),
    ];
    if (hoveredCategory != null &&
        !reportItems.any((item) => item.category == hoveredCategory)) {
      hoveredCategory = null;
    }
    final chartTotal = reportItems.fold<double>(
      0,
      (sum, item) => sum + item.visibleAmount,
    );
    final activeCategory = hoveredCategory;
    final activeItem = itemForCategory(reportItems, activeCategory);
    final theme = Theme.of(context);
    const chartSize = Size.square(210);

    Widget buildChart() {
      final chart = GestureDetector(
        onTapDown: (details) => setState(
          () => hoveredCategory = categoryAtPosition(
            details.localPosition,
            chartSize,
            reportItems,
            chartTotal,
          ),
        ),
        child: SizedBox.fromSize(
          size: chartSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: chartSize,
                painter: PieChartPainter(
                  items: reportItems,
                  total: chartTotal,
                  activeCategory: activeCategory,
                  centerColor: theme.colorScheme.surface,
                ),
              ),
              SizedBox(
                width: 96,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeItem?.category ?? 'Total',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(
                        color: theme.colorScheme.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activeItem == null
                          ? money(widget.total)
                          : money(activeItem.visibleAmount),
                      textAlign: TextAlign.center,
                      style: AppText.titleSm(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (activeItem != null && widget.total > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${activeItem.percentOf(widget.total).toStringAsFixed(1)}%',
                        textAlign: TextAlign.center,
                        style: AppText.caption(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        onHover: (event) => setState(
          () => hoveredCategory = categoryAtPosition(
            event.localPosition,
            chartSize,
            reportItems,
            chartTotal,
          ),
        ),
        onExit: (_) => setState(() => hoveredCategory = null),
        child: chart,
      );
    }

    final labels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in reportItems)
          MouseRegion(
            onEnter: (_) => setState(() => hoveredCategory = item.category),
            onExit: (_) => setState(() => hoveredCategory = null),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: activeCategory == item.category
                      ? item.color.withValues(alpha: 0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: activeCategory == item.category
                        ? item.color.withValues(alpha: 0.45)
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: item.color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.category,
                            style: AppText.bodyMd(
                              color: theme.colorScheme.onSurface,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          money(item.visibleAmount),
                          style: AppText.bodyMd(
                            color: theme.colorScheme.onSurface,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: widget.total == 0
                            ? 0
                            : item.visibleAmount / widget.total,
                        color: item.color,
                        backgroundColor: item.color.withValues(alpha: 0.12),
                        minHeight: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Expenses  ${money(widget.total)}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              if (constraints.maxWidth < 620) ...[
                Center(child: buildChart()),
                const SizedBox(height: 12),
                labels,
              ] else
                Row(
                  children: [
                    buildChart(),
                    const SizedBox(width: 28),
                    Expanded(child: labels),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfitTrendCard extends StatefulWidget {
  const ProfitTrendCard({super.key, required this.repository});

  final FinanceRepository repository;

  @override
  State<ProfitTrendCard> createState() => _ProfitTrendCardState();
}

class _ProfitTrendCardState extends State<ProfitTrendCard> {
  int? hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthDates = [
      for (var offset = 5; offset >= 0; offset--)
        DateTime(now.year, now.month - offset),
    ];
    final values = [
      for (final month in monthDates)
        widget.repository.cashReceivedForMonth(month) -
            widget.repository.refundForMonth(month) -
            widget.repository.expenseForMonth(month),
    ];
    final monthLabels = [
      for (final month in monthDates) shortMonthName(month.month - 1),
    ];
    final incomes = [
      for (final month in monthDates)
        widget.repository.cashReceivedForMonth(month),
    ];
    final investments = [
      for (final month in monthDates)
        widget.repository.investmentForMonth(month),
    ];
    final refunds = [
      for (final month in monthDates) widget.repository.refundForMonth(month),
    ];
    final expenses = [
      for (final month in monthDates) widget.repository.expenseForMonth(month),
    ];
    final scheme = Theme.of(context).colorScheme;
    final activeIndex = hoveredIndex;
    final activeNet = activeIndex == null ? null : values[activeIndex];
    final activeColor = activeNet == null
        ? scheme.onSurfaceVariant
        : activeNet >= 0
        ? colorIncome
        : colorExpense;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Net Profit Trend',
                  style: AppText.titleLg(color: scheme.onSurface),
                ),
                const Spacer(),
                if (activeIndex != null) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${monthLabels[activeIndex]} · ${money(activeNet!)}',
                        style: AppText.titleSm(color: activeColor),
                      ),
                      Text(
                        'Cash ${money(incomes[activeIndex])} · Invest ${money(investments[activeIndex])}',
                        style: AppText.caption(color: scheme.onSurfaceVariant),
                      ),
                      Text(
                        'Refund ${money(refunds[activeIndex])} · Expense ${money(expenses[activeIndex])}',
                        style: AppText.caption(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ] else
                  Text(
                    'Hover a point for details',
                    style: AppText.caption(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 200,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chartSize = Size(constraints.maxWidth, 200);
                  final chart = GestureDetector(
                    onTapDown: (details) => setState(
                      () => hoveredIndex = profitIndexAtPosition(
                        details.localPosition,
                        chartSize,
                        values.length,
                      ),
                    ),
                    child: CustomPaint(
                      painter: ProfitLinePainter(
                        values: values,
                        labels: monthLabels,
                        activeIndex: activeIndex,
                        gridColor: scheme.outlineVariant.withValues(alpha: 0.5),
                        labelColor: scheme.onSurfaceVariant,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  );
                  return MouseRegion(
                    onHover: (event) => setState(
                      () => hoveredIndex = profitIndexAtPosition(
                        event.localPosition,
                        chartSize,
                        values.length,
                      ),
                    ),
                    onExit: (_) => setState(() => hoveredIndex = null),
                    child: chart,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String shortMonthName(int index) {
  const shortNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return shortNames[index];
}

class ProfitLinePainter extends CustomPainter {
  const ProfitLinePainter({
    required this.values,
    required this.labels,
    required this.gridColor,
    required this.labelColor,
    this.activeIndex,
  });

  final List<double> values;
  final List<String> labels;
  final Color gridColor;
  final Color labelColor;
  final int? activeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final chartHeight = size.height - 24;
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = math.max(1.0, maxValue - minValue);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;
    for (var row = 0; row <= 3; row++) {
      final y = row / 3 * chartHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    for (var index = 0; index < values.length; index++) {
      final x = values.length == 1
          ? 0.0
          : index / (values.length - 1) * size.width;
      final y =
          chartHeight -
          ((values[index] - minValue) / range * (chartHeight - 24)) -
          12;
      points.add(Offset(x, y));
    }

    if (activeIndex != null &&
        activeIndex! >= 0 &&
        activeIndex! < points.length) {
      final activePoint = points[activeIndex!];
      final guidePaint = Paint()
        ..color = gridColor
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(activePoint.dx, 0),
        Offset(activePoint.dx, chartHeight),
        guidePaint,
      );
    }

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (var index = 1; index < points.length; index++) {
      final p0 = points[index - 1];
      final p1 = points[index];
      path.cubicTo(
        p0.dx + (p1.dx - p0.dx) / 2,
        p0.dy,
        p0.dx + (p1.dx - p0.dx) / 2,
        p1.dy,
        p1.dx,
        p1.dy,
      );
    }

    final fillPath = Path()..addPath(path, Offset.zero);
    fillPath.lineTo(size.width, chartHeight);
    fillPath.lineTo(0, chartHeight);
    fillPath.close();

    final positive = values.last >= 0;
    final chartColor = positive
        ? const Color(0xff16a34a)
        : const Color(0xffdc2626);

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          chartColor.withValues(alpha: 0.18),
          chartColor.withValues(alpha: 0.00),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, chartHeight));
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = chartColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final pointVal = values[i];
      final ptColor = pointVal >= 0
          ? const Color(0xff16a34a)
          : const Color(0xffdc2626);
      final isActive = activeIndex == i;
      final outerRadius = isActive ? 9.0 : 6.0;
      final innerRadius = isActive ? 5.0 : 3.0;

      canvas.drawCircle(
        pt,
        outerRadius,
        Paint()..color = ptColor.withValues(alpha: isActive ? 0.35 : 0.25),
      );
      canvas.drawCircle(pt, innerRadius, Paint()..color = ptColor);
    }

    for (var i = 0; i < labels.length; i++) {
      final isActive = activeIndex == i;
      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: AppText.caption(
            color: isActive ? labelColor : labelColor.withValues(alpha: 0.75),
          ).copyWith(fontWeight: isActive ? FontWeight.w700 : FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final x = labels.length == 1
          ? size.width / 2 - textPainter.width / 2
          : i / (labels.length - 1) * size.width - textPainter.width / 2;
      final clampedX = x.clamp(0.0, size.width - textPainter.width);
      textPainter.paint(canvas, Offset(clampedX, chartHeight + 8));
    }
  }

  @override
  bool shouldRepaint(ProfitLinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.labels != labels ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.activeIndex != activeIndex;
  }
}

class NetIncomeTrendReportCard extends StatefulWidget {
  const NetIncomeTrendReportCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.points,
  });

  factory NetIncomeTrendReportCard.dashboard({
    Key? key,
    required FinanceRepository repository,
  }) {
    final now = DateTime.now();
    final points = [
      for (var offset = 5; offset >= 0; offset--)
        netIncomeTrendPoint(
          repository.reportEntriesForCurrentUser,
          DateTime(now.year, now.month - offset),
          NetIncomeTrendPeriod.month,
        ),
    ];
    return NetIncomeTrendReportCard(
      key: key,
      title: 'Net Income Trend',
      subtitle: 'Cash received less refunds and expenses',
      points: points,
    );
  }

  factory NetIncomeTrendReportCard.reports({
    Key? key,
    required List<LedgerEntry> entries,
    required ReportPeriod period,
    required DateTime selectedDay,
    required DateTime selectedMonth,
    required int selectedYear,
    required List<int> availableYears,
  }) {
    if (period == ReportPeriod.year) {
      final years = availableYears.toSet().toList()..sort();
      return NetIncomeTrendReportCard(
        key: key,
        title: 'Net Income by Year',
        subtitle: 'Cash received less refunds and expenses',
        points: [
          for (final year in years)
            netIncomeTrendPoint(
              entries,
              DateTime(year),
              NetIncomeTrendPeriod.year,
            ),
        ],
      );
    }

    final chartYear = switch (period) {
      ReportPeriod.day => selectedDay.year,
      ReportPeriod.month => selectedMonth.year,
      ReportPeriod.year => selectedYear,
    };
    return NetIncomeTrendReportCard(
      key: key,
      title: 'Net Income by Month',
      subtitle: 'Cash received less refunds and expenses',
      points: [
        for (var month = 1; month <= 12; month++)
          netIncomeTrendPoint(
            entries,
            DateTime(chartYear, month),
            NetIncomeTrendPeriod.month,
          ),
      ],
    );
  }

  final String title;
  final String subtitle;
  final List<NetIncomeTrendPoint> points;

  @override
  State<NetIncomeTrendReportCard> createState() =>
      _NetIncomeTrendReportCardState();
}

class _NetIncomeTrendReportCardState extends State<NetIncomeTrendReportCard> {
  int? hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final values = [for (final point in points) point.netIncome];
    final labels = [for (final point in points) point.label];
    final scheme = Theme.of(context).colorScheme;
    final activeIndex =
        hoveredIndex != null &&
            hoveredIndex! >= 0 &&
            hoveredIndex! < points.length
        ? hoveredIndex
        : null;
    final activePoint = activeIndex == null ? null : points[activeIndex];
    final activeColor = activePoint == null
        ? scheme.onSurfaceVariant
        : activePoint.netIncome >= 0
        ? colorIncome
        : colorExpense;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: AppText.titleLg(color: scheme.onSurface),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle,
                        style: AppText.caption(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (activePoint != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${activePoint.label}{${money(activePoint.netIncome)}}',
                        style: AppText.titleSm(color: activeColor),
                      ),
                      Text(
                        'Cash ${money(activePoint.income)}, Expense ${money(activePoint.expense)}',
                        style: AppText.caption(color: scheme.onSurfaceVariant),
                      ),
                      Text(
                        'Invest ${money(activePoint.investment)}, Refund ${money(activePoint.refund)}',
                        style: AppText.caption(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  )
                else
                  Text(
                    'Hover a point for details',
                    style: AppText.caption(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 210,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final chartSize = Size(constraints.maxWidth, 210);
                  final chart = GestureDetector(
                    onTapDown: (details) => setState(
                      () => hoveredIndex = profitIndexAtPosition(
                        details.localPosition,
                        chartSize,
                        values.length,
                      ),
                    ),
                    child: CustomPaint(
                      painter: ProfitLinePainter(
                        values: values,
                        labels: labels,
                        activeIndex: activeIndex,
                        gridColor: scheme.outlineVariant.withValues(alpha: 0.5),
                        labelColor: scheme.onSurfaceVariant,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  );
                  return MouseRegion(
                    onHover: (event) => setState(
                      () => hoveredIndex = profitIndexAtPosition(
                        event.localPosition,
                        chartSize,
                        values.length,
                      ),
                    ),
                    onExit: (_) => setState(() => hoveredIndex = null),
                    child: chart,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum NetIncomeTrendPeriod { month, year }

class NetIncomeTrendPoint {
  const NetIncomeTrendPoint({
    required this.label,
    required this.income,
    required this.expense,
    required this.investment,
    required this.refund,
  });

  final String label;
  final double income;
  final double expense;
  final double investment;
  final double refund;

  double get netIncome => income - expense - refund;
}

NetIncomeTrendPoint netIncomeTrendPoint(
  List<LedgerEntry> entries,
  DateTime period,
  NetIncomeTrendPeriod trendPeriod,
) {
  final label = switch (trendPeriod) {
    NetIncomeTrendPeriod.month => shortMonthName(period.month - 1),
    NetIncomeTrendPeriod.year => '${period.year}',
  };
  return NetIncomeTrendPoint(
    label: label,
    income: cashReceivedAmountForPeriod(entries, period, trendPeriod),
    expense: netIncomeAmountForPeriod(
      entries,
      LedgerEntryType.expense,
      period,
      trendPeriod,
    ),
    investment: netIncomeAmountForPeriod(
      entries,
      LedgerEntryType.investment,
      period,
      trendPeriod,
    ),
    refund: netIncomeAmountForPeriod(
      entries,
      LedgerEntryType.refund,
      period,
      trendPeriod,
    ),
  );
}

double cashReceivedAmountForPeriod(
  List<LedgerEntry> entries,
  DateTime period,
  NetIncomeTrendPeriod trendPeriod,
) {
  if (trendPeriod == NetIncomeTrendPeriod.month) {
    return cashReceivedAmountForMonth(entries, period);
  }
  var amount = 0.0;
  for (var month = 1; month <= 12; month++) {
    amount += cashReceivedAmountForMonth(entries, DateTime(period.year, month));
  }
  return amount;
}

double cashReceivedAmountForMonth(List<LedgerEntry> entries, DateTime month) {
  return entries
      .where(
        (entry) =>
            entry.type == LedgerEntryType.income &&
            entry.createdAt.year == month.year &&
            entry.createdAt.month == month.month,
      )
      .fold<double>(0, (sum, entry) => sum + entry.amount);
}

double netIncomeAmountForPeriod(
  List<LedgerEntry> entries,
  LedgerEntryType type,
  DateTime period,
  NetIncomeTrendPeriod trendPeriod,
) {
  if (trendPeriod == NetIncomeTrendPeriod.month) {
    return reportAmountForMonth(entries, type, period);
  }
  var amount = 0.0;
  for (var month = 1; month <= 12; month++) {
    amount += reportAmountForMonth(entries, type, DateTime(period.year, month));
  }
  return amount;
}

double reportAmountForMonth(
  List<LedgerEntry> entries,
  LedgerEntryType type,
  DateTime month,
) {
  final typedEntries = entries
      .where((entry) => entry.type == type)
      .toList(growable: false);
  return typedEntries.fold<double>(
    0,
    (sum, entry) => sum + reportEntryAmountForMonth(entry, month),
  );
}
