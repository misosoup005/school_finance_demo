part of 'home_shell.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.repository,
    required this.onNavigateToStudents,
    this.showInlineAlerts = true,
  });

  final FinanceRepository repository;
  final ValueChanged<String> onNavigateToStudents;
  final bool showInlineAlerts;

  @override
  State<DashboardPage> createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  final _collectionKey = GlobalKey();
  final _expenseKey = GlobalKey();

  void scrollToCollection() {
    final ctx = _collectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  void scrollToExpense() {
    final ctx = _expenseKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = widget.repository;
    final now = DateTime.now();
    final expenses = <String, double>{};
    for (final entry in repository.entries) {
      if (entry.type != LedgerEntryType.expense ||
          !DateUtils.isSameMonth(now, entry.createdAt)) {
        continue;
      }
      expenses[entry.category] = (expenses[entry.category] ?? 0) + entry.amount;
    }
    final expenseItems = [for (final e in expenses.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SectionHeader(title: 'School Overview'),
        DashboardMetricCarousel(
          metrics: [
            DashboardMetricData(
              icon: Icons.people_outline,
              label: 'Total Students',
              value: '${repository.students.length}',
              color: const Color(0xff0a84ff),
            ),
            DashboardMetricData(
              icon: Icons.trending_up,
              label: 'Monthly Income',
              value: money(repository.monthlyRevenue),
              color: const Color(0xff28784f),
            ),
            DashboardMetricData(
              icon: Icons.calendar_month_outlined,
              label: 'Yearly Income',
              value: money(repository.yearlyRevenue),
              color: const Color(0xff0f766e),
            ),
            DashboardMetricData(
              icon: Icons.trending_down,
              label: 'Monthly Expenses',
              value: money(repository.monthlyExpenses),
              color: const Color(0xffa54c3d),
            ),
            DashboardMetricData(
              icon: Icons.event_busy_outlined,
              label: 'Yearly Expenses',
              value: money(repository.yearlyExpenses),
              color: const Color(0xffb45309),
            ),
            DashboardMetricData(
              icon: Icons.show_chart,
              label: 'Net Profit',
              value: money(repository.netProfit),
              color: repository.netProfit >= 0
                  ? const Color(0xff248a3d)
                  : const Color(0xffff375f),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeader(key: _collectionKey, title: 'Fee Collection'),
        CollectionProgressCard(repository: repository),
        const SizedBox(height: 12),
        SummaryGrid(
          desktopColumns: 3,
          tabletColumns: 3,
          mobileColumns: 1,
          children: [
            MetricCard(
              icon: Icons.notification_important_outlined,
              label: 'Over 30 Days Late',
              value: '${repository.latePaymentCount}',
              color: const Color(0xffff375f),
            ),
            MetricCard(
              icon: Icons.school_outlined,
              label: 'Tuition Paid This Month',
              value: money(repository.tuitionCollectedForMonth(now)),
              color: const Color(0xff5e5ce6),
            ),
            MetricCard(
              icon: Icons.calendar_today_outlined,
              label: 'Tuition Paid This Year',
              value: money(repository.tuitionCollectedForYear(now.year)),
              color: const Color(0xffbf5af2),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeader(key: _expenseKey, title: 'Monthly Spending'),
        ExpenseKpiPieCard(
          total: repository.monthlyExpenses,
          items: expenseItems,
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Profitability'),
        LayoutBuilder(
          builder: (context, constraints) {
            final metrics = SummaryGrid(
              desktopColumns: 5,
              tabletColumns: 3,
              mobileColumns: 2,
              children: [
                MetricCard(
                  icon: Icons.stacked_line_chart,
                  label: 'Gross Profit',
                  value: money(repository.grossProfit),
                  color: const Color(0xff0a84ff),
                ),
                MetricCard(
                  icon: Icons.show_chart,
                  label: 'Net Profit',
                  value: money(repository.netProfit),
                  color: const Color(0xff248a3d),
                ),
                MetricCard(
                  icon: Icons.percent,
                  label: 'Profit Margin',
                  value: '${repository.profitMargin.toStringAsFixed(1)}%',
                  color: const Color(0xff5e5ce6),
                ),
                MetricCard(
                  icon: Icons.speed,
                  label: 'Operating Margin',
                  value: '${repository.operatingMargin.toStringAsFixed(1)}%',
                  color: const Color(0xffff9f0a),
                ),
                MetricCard(
                  icon: Icons.person_outline,
                  label: 'Cost per Student',
                  value: money(repository.costPerStudent),
                  color: const Color(0xffbf5af2),
                ),
              ],
            );
            return Column(
              children: [
                ProfitTrendCard(repository: repository),
                const SizedBox(height: 12),
                NetIncomeTrendReportCard.dashboard(repository: repository),
                const SizedBox(height: 12),
                metrics,
              ],
            );
          },
        ),
        if (widget.showInlineAlerts) ...[
          const SizedBox(height: 24),
          const SectionHeader(title: 'Alerts'),
          _AlertsCard(
            alerts: repository.financeAlerts,
            onAlertTapped: (alert) {
              switch (alert.type) {
                case FinanceAlertType.overduePayments:
                  widget.onNavigateToStudents('overdue');
                case FinanceAlertType.paymentsDueSoon:
                  widget.onNavigateToStudents('dueSoon');
                case FinanceAlertType.collectionRateLow:
                  scrollToCollection();
                case FinanceAlertType.budgetExceeded:
                  scrollToExpense();
              }
            },
          ),
        ],
      ],
    );
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.alerts, required this.onAlertTapped});

  final List<FinanceAlert> alerts;
  final ValueChanged<FinanceAlert> onAlertTapped;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (alerts.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0x1f248a3d),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 18,
                color: Color(0xff248a3d),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'All clear — no finance alerts',
              style: AppText.bodyMd(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final alert in alerts)
          _AlertCard(alert: alert, onTap: () => onAlertTapped(alert)),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.onTap});

  final FinanceAlert alert;
  final VoidCallback onTap;

  static const _severityColor = {
    FinanceAlertSeverity.info: Color(0xff0a84ff),
    FinanceAlertSeverity.warning: Color(0xffa45a08),
    FinanceAlertSeverity.critical: Color(0xffff375f),
  };

  static const _typeIcon = {
    FinanceAlertType.overduePayments: Icons.person_off_outlined,
    FinanceAlertType.paymentsDueSoon: Icons.alarm_outlined,
    FinanceAlertType.collectionRateLow: Icons.trending_down_rounded,
    FinanceAlertType.budgetExceeded: Icons.account_balance_wallet_outlined,
  };

  static const _ctaLabel = {
    FinanceAlertType.overduePayments: 'Review overdue students',
    FinanceAlertType.paymentsDueSoon: 'See students due soon',
    FinanceAlertType.collectionRateLow: 'View fee collection',
    FinanceAlertType.budgetExceeded: 'View monthly spending',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _severityColor[alert.severity]!;
    final icon = _typeIcon[alert.type]!;
    final cta = _ctaLabel[alert.type]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(12),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 17, color: color),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  alert.title,
                                  style: AppText.titleMd(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  alert.message,
                                  style: AppText.bodyMd(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Row(
                                  children: [
                                    Text(
                                      cta,
                                      style: AppText.caption(color: color),
                                    ),
                                    const SizedBox(width: 3),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 11,
                                      color: color,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertsSidePanel extends StatelessWidget {
  const _AlertsSidePanel({
    required this.alerts,
    required this.onClosed,
    required this.onNavigateToStudents,
    required this.onScrollToCollection,
    required this.onScrollToExpense,
  });

  final List<FinanceAlert> alerts;
  final VoidCallback onClosed;
  final ValueChanged<String> onNavigateToStudents;
  final VoidCallback onScrollToCollection;
  final VoidCallback onScrollToExpense;

  void _handleTap(FinanceAlert alert) {
    switch (alert.type) {
      case FinanceAlertType.overduePayments:
        onNavigateToStudents('overdue');
      case FinanceAlertType.paymentsDueSoon:
        onNavigateToStudents('dueSoon');
      case FinanceAlertType.collectionRateLow:
        onScrollToCollection();
      case FinanceAlertType.budgetExceeded:
        onScrollToExpense();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 320,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)),
        border: Border(left: BorderSide(color: scheme.outlineVariant)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(-6, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 84,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            color: scheme.surface,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xffff375f).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_rounded,
                    size: 18,
                    color: Color(0xffff375f),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alerts',
                        style: AppText.displaySm(color: scheme.onSurface),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        alerts.isEmpty
                            ? 'Everything looks good right now'
                            : '${alerts.length} ${alerts.length == 1 ? 'issue needs' : 'issues need'} your attention',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyLg(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: alerts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0x1f248a3d),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 24,
                            color: Color(0xff248a3d),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'All clear',
                          style: AppText.titleSm(color: scheme.onSurface),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No finance alerts right now',
                          style: AppText.bodyMd(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      for (final alert in alerts)
                        _AlertCard(
                          alert: alert,
                          onTap: () => _handleTap(alert),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AlertPanelToggle extends StatelessWidget {
  const _AlertPanelToggle({
    required this.isOpen,
    required this.alertCount,
    required this.onToggle,
  });

  final bool isOpen;
  final int alertCount;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showBadge = !isOpen && alertCount > 0;
    return Tooltip(
      message: isOpen ? 'Hide alerts' : 'Show alerts',
      child: GestureDetector(
        onTap: onToggle,
        child: Container(
          width: 20,
          height: 60,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(10),
            ),
            border: Border(
              top: BorderSide(color: scheme.outlineVariant),
              left: BorderSide(color: scheme.outlineVariant),
              bottom: BorderSide(color: scheme.outlineVariant),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 6,
                offset: const Offset(-2, 0),
              ),
            ],
          ),
          child: Center(
            child: showBadge
                ? Badge(
                    isLabelVisible: true,
                    label: Text('$alertCount'),
                    child: Icon(
                      Icons.chevron_left_rounded,
                      size: 14,
                      color: scheme.primary,
                    ),
                  )
                : Icon(
                    isOpen
                        ? Icons.chevron_right_rounded
                        : Icons.chevron_left_rounded,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
          ),
        ),
      ),
    );
  }
}

class GradientCircularProgressPainter extends CustomPainter {
  const GradientCircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  final double progress;
  final Color color;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress track
    if (progress > 0) {
      final progressPaint = Paint()
        ..strokeWidth = 12
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      progressPaint.shader = SweepGradient(
        colors: [color.withValues(alpha: 0.7), color],
        stops: const [0.0, 1.0],
        startAngle: -math.pi / 2,
        endAngle: -math.pi / 2 + (math.pi * 2 * progress),
      ).createShader(rect);

      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(GradientCircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}

class CollectionProgressCard extends StatelessWidget {
  const CollectionProgressCard({super.key, required this.repository});

  final FinanceRepository repository;

  @override
  Widget build(BuildContext context) {
    final progress = (repository.collectionRate / 100).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 740;
            final chart = SizedBox(
              width: 190,
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size.square(190),
                    painter: GradientCircularProgressPainter(
                      progress: progress,
                      color: const Color(0xff16a34a),
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${repository.collectionRate.toStringAsFixed(1)}%',
                        style: AppText.displayLg(),
                      ),
                      Text(
                        'Collection Rate',
                        style: AppText.bodySm(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
            final totals = [
              _ProgressNumber(
                label: 'Received',
                value: money(repository.collectedFees),
                color: colorIncome,
              ),
              _ProgressNumber(
                label: 'Receivable',
                value: money(repository.totalReceivables),
                color: colorWarning,
              ),
              _ProgressNumber(
                label: 'Total Fees',
                value: money(repository.totalFeesToCollect),
                color: Theme.of(context).colorScheme.primary,
              ),
            ];
            final numbers = LayoutBuilder(
              builder: (context, space) {
                if (space.maxWidth < 510) {
                  return Column(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: totals,
                  );
                }
                return Row(
                  spacing: 12,
                  children: [
                    for (final total in totals) Expanded(child: total),
                  ],
                );
              },
            );
            return compact
                ? Column(children: [chart, const SizedBox(height: 20), numbers])
                : Row(
                    children: [
                      chart,
                      const SizedBox(width: 32),
                      Expanded(child: numbers),
                    ],
                  );
          },
        ),
      ),
    );
  }
}

class _ProgressNumber extends StatelessWidget {
  const _ProgressNumber({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodySm(
                    color: scheme.onSurfaceVariant,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppText.titleLg(
                color: scheme.onSurface,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
