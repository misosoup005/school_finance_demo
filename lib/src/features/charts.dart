part of 'home_shell.dart';

class ReportChartCard extends StatelessWidget {
  const ReportChartCard({
    super.key,
    this.title = 'Category Distribution',
    required this.items,
    required this.total,
    required this.activeCategory,
    required this.onCategoryHover,
    required this.onHoverExit,
    required this.onCategorySelected,
  });

  final String title;
  final List<CategoryReportItem> items;
  final double total;
  final String? activeCategory;
  final ValueChanged<String?> onCategoryHover;
  final VoidCallback onHoverExit;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final activeItem = itemForCategory(items, activeCategory);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              total == 0 ? 'No matching records' : money(total),
              style: AppText.displaySm(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 280,
              child: Center(
                child: items.isEmpty
                    ? const Icon(
                        Icons.pie_chart_outline,
                        size: 96,
                        color: Color(0xff98a29a),
                      )
                    : Builder(
                        builder: (context) {
                          final chart = GestureDetector(
                            onTapDown: (details) => onCategorySelected(
                              categoryAtPosition(
                                details.localPosition,
                                const Size.square(260),
                                items,
                                total,
                              ),
                            ),
                            child: SizedBox.square(
                              dimension: 260,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size.square(260),
                                    painter: PieChartPainter(
                                      items: items,
                                      total: total,
                                      activeCategory: activeCategory,
                                      centerColor: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 108,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          activeItem?.category ?? 'Total',
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          activeItem == null
                                              ? '100%'
                                              : activeItem.isRestricted
                                              ? ''
                                              : '${activeItem.percentOf(total).toStringAsFixed(1)}%',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                          if (MediaQuery.sizeOf(context).width < 760) {
                            return chart;
                          }
                          return MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onHover: (event) => onCategoryHover(
                              categoryAtPosition(
                                event.localPosition,
                                const Size.square(260),
                                items,
                                total,
                              ),
                            ),
                            onExit: (_) => onHoverExit(),
                            child: chart,
                          );
                        },
                      ),
              ),
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (final item in items)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: item.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          item.isRestricted
                              ? item.category
                              : '${item.category} ${item.percentOf(total).toStringAsFixed(0)}%',
                          style: AppText.caption(),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CategoryBreakdownCard extends StatelessWidget {
  const CategoryBreakdownCard({
    super.key,
    this.title = 'Category Breakdown',
    required this.items,
    required this.total,
    required this.activeCategory,
    required this.onCategoryHover,
    required this.onHoverExit,
    required this.onCategorySelected,
  });

  final String title;
  final List<CategoryReportItem> items;
  final double total;
  final String? activeCategory;
  final ValueChanged<String?> onCategoryHover;
  final VoidCallback onHoverExit;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('No records for this period')),
              )
            else
              for (final item in items)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => onCategoryHover(item.category),
                  onExit: (_) => onHoverExit(),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onCategorySelected(item.category),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      margin: const EdgeInsets.only(bottom: 8),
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
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: item.color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.category,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                LinearProgressIndicator(
                                  value: item.isRestricted || total == 0
                                      ? 0
                                      : item.visibleAmount / total,
                                  color: item.isRestricted
                                      ? const Color(0xffcfd4dc)
                                      : item.color,
                                  backgroundColor: item.isRestricted
                                      ? const Color(0xffe5e7eb)
                                      : item.color.withValues(alpha: 0.15),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (item.isRestricted)
                                const _RestrictedValueBlock()
                              else ...[
                                Text(
                                  money(item.visibleAmount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${item.percentOf(total).toStringAsFixed(1)}%',
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

enum ReportPeriod { day, month, year }

class CategoryReportItem {
  const CategoryReportItem({
    required this.category,
    required this.amount,
    required this.color,
    this.isRestricted = false,
  });

  final String category;
  final double? amount;
  final Color color;
  final bool isRestricted;

  double get visibleAmount => amount ?? 0;

  double percentOf(double total) =>
      total == 0 ? 0 : visibleAmount / total * 100;
}

CategoryReportItem? itemForCategory(
  List<CategoryReportItem> items,
  String? category,
) {
  if (category == null) return null;
  for (final item in items) {
    if (item.category == category) return item;
  }
  return null;
}

String? categoryAtPosition(
  Offset position,
  Size size,
  List<CategoryReportItem> items,
  double total,
) {
  if (items.isEmpty || total == 0) return null;
  final center = Offset(size.width / 2, size.height / 2);
  final offset = position - center;
  final distance = offset.distance;
  final outerRadius = size.shortestSide / 2;
  final innerRadius = outerRadius * 0.40;
  if (distance < innerRadius || distance > outerRadius) return null;

  var angle = math.atan2(offset.dy, offset.dx);
  angle = angle < -math.pi / 2 ? angle + math.pi * 2 : angle;
  final normalized = angle + math.pi / 2;
  var start = 0.0;
  for (final item in items) {
    if (item.isRestricted) continue;
    final sweep = item.visibleAmount / total * math.pi * 2.0;
    if (normalized >= start && normalized <= start + sweep) {
      return item.category;
    }
    start += sweep;
  }
  final visibleItems = items.where((item) => !item.isRestricted).toList();
  return visibleItems.isEmpty ? null : visibleItems.last.category;
}

int? profitIndexAtPosition(Offset position, Size size, int pointCount) {
  if (pointCount <= 0) return null;
  const labelBand = 24.0;
  final chartHeight = size.height - labelBand;
  if (position.dy < 0 || position.dy > chartHeight + 8) return null;
  if (pointCount == 1) return 0;

  final step = size.width / (pointCount - 1);
  var bestIndex = 0;
  var bestDistance = double.infinity;
  for (var index = 0; index < pointCount; index++) {
    final x = index / (pointCount - 1) * size.width;
    final distance = (position.dx - x).abs();
    if (distance < bestDistance) {
      bestDistance = distance;
      bestIndex = index;
    }
  }
  if (bestDistance > step * 0.55) return null;
  return bestIndex;
}

List<Color> _getReportPalette(LedgerEntryType type) {
  // Return a diverse, beautiful, high-contrast palette of premium colors
  // to ensure slices in the pie/donut chart are easily distinguishable.
  return const [
    Color(0xff0ea5e9), // sky blue
    Color(0xff10b981), // emerald green
    Color(0xff8b5cf6), // violet
    Color(0xfff97316), // orange
    Color(0xffec4899), // rose
    Color(0xff06b6d4), // cyan
    Color(0xfff59e0b), // amber
    Color(0xff14b8a6), // teal
    Color(0xff6366f1), // indigo
    Color(0xffef4444), // red
  ];
}

List<CategoryReportItem> buildCategoryReport(
  List<LedgerEntry> entries, {
  required FinanceRepository repository,
  required LedgerEntryType type,
  required ReportPeriod period,
  required DateTime selectedDay,
  required DateTime selectedMonth,
  required int selectedYear,
}) {
  final totals = <String, double>{};
  final reportCategories = repository.categories
      .where((category) => category.type == type)
      .toList(growable: false);
  for (final entry in entries) {
    if (entry.type != type) continue;
    final created = entry.createdAt;
    final amount = switch (period) {
      ReportPeriod.day =>
        DateUtils.isSameDay(created, selectedDay) ? entry.amount : 0.0,
      ReportPeriod.month => reportEntryAmountForMonth(entry, selectedMonth),
      ReportPeriod.year =>
        List.generate(12, (i) => DateTime(selectedYear, i + 1)).fold(
          0.0,
          (sum, month) => sum + reportEntryAmountForMonth(entry, month),
        ),
    };
    totals.update(
      entry.category,
      (value) => value + amount,
      ifAbsent: () => amount,
    );
  }
  final colors = _getReportPalette(type);
  return [
    for (var i = 0; i < reportCategories.length; i++)
      CategoryReportItem(
        category: reportCategories[i].name,
        amount: totals[reportCategories[i].name] ?? 0.0,
        color: colors[i % colors.length],
      ),
  ];
}

List<CategoryReportItem> buildCashReceivedCategoryReport(
  List<LedgerEntry> entries, {
  required FinanceRepository repository,
  required ReportPeriod period,
  required DateTime selectedDay,
  required DateTime selectedMonth,
  required int selectedYear,
}) {
  final totals = <String, double>{};
  final incomeCategories = repository.categories
      .where((category) => category.type == LedgerEntryType.income)
      .toList(growable: false);
  for (final entry in entries) {
    if (entry.type != LedgerEntryType.income) continue;
    final inPeriod = switch (period) {
      ReportPeriod.day =>
        entry.createdAt.year == selectedDay.year &&
            entry.createdAt.month == selectedDay.month &&
            entry.createdAt.day == selectedDay.day,
      ReportPeriod.month =>
        entry.createdAt.year == selectedMonth.year &&
            entry.createdAt.month == selectedMonth.month,
      ReportPeriod.year => entry.createdAt.year == selectedYear,
    };
    if (!inPeriod) continue;
    totals.update(
      entry.category,
      (value) => value + entry.amount,
      ifAbsent: () => entry.amount,
    );
  }
  final colors = _getReportPalette(LedgerEntryType.income);
  return [
    for (var i = 0; i < incomeCategories.length; i++)
      CategoryReportItem(
        category: incomeCategories[i].name,
        amount: totals[incomeCategories[i].name] ?? 0.0,
        color: colors[i % colors.length],
      ),
  ];
}

List<int> reportYears(List<LedgerEntry> entries) {
  final years = entries.map((entry) => entry.createdAt.year).toSet()
    ..add(DateTime.now().year);
  for (final entry in entries) {
    for (final value
        in entry.tuitionDetails?.paidMonths ?? entry.recurringMonths) {
      final paidMonth = feeMonthDate(value, fallbackYear: entry.createdAt.year);
      years.add(paidMonth.year);
    }
  }
  final sorted = years.toList()..sort((a, b) => b.compareTo(a));
  return sorted;
}

class PieChartPainter extends CustomPainter {
  const PieChartPainter({
    required this.items,
    required this.total,
    required this.activeCategory,
    required this.centerColor,
  });

  final List<CategoryReportItem> items;
  final double total;
  final String? activeCategory;
  final Color centerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final strokeWidth = size.shortestSide * 0.18;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    var start = -math.pi / 2.0;
    for (final item in items) {
      if (item.isRestricted) continue;
      final isActive = item.category == activeCategory;
      final sweep = total == 0
          ? 0.0
          : (item.visibleAmount / total) * math.pi * 2.0;
      paint.color = item.color;
      paint.strokeWidth = isActive ? strokeWidth * 1.14 : strokeWidth;
      final activeOffset =
          Offset(math.cos(start + sweep / 2), math.sin(start + sweep / 2)) *
          (isActive ? 8.0 : 0.0);
      final activeRect = rect
          .shift(activeOffset)
          .deflate(paint.strokeWidth / 2);
      canvas.drawArc(activeRect, start, sweep, false, paint);
      start += sweep;
    }
    final centerPaint = Paint()..color = centerColor;
    canvas.drawCircle(rect.center, size.shortestSide * 0.22, centerPaint);
  }

  @override
  bool shouldRepaint(PieChartPainter oldDelegate) {
    return oldDelegate.items != items ||
        oldDelegate.total != total ||
        oldDelegate.activeCategory != activeCategory ||
        oldDelegate.centerColor != centerColor;
  }
}
