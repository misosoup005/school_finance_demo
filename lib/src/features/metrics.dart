part of 'home_shell.dart';

class DashboardMetricData {
  const DashboardMetricData({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
}

class DashboardMetricCarousel extends StatefulWidget {
  const DashboardMetricCarousel({super.key, required this.metrics});

  final List<DashboardMetricData> metrics;

  @override
  State<DashboardMetricCarousel> createState() =>
      _DashboardMetricCarouselState();
}

class _DashboardMetricCarouselState extends State<DashboardMetricCarousel> {
  int? _activeIndex;

  @override
  Widget build(BuildContext context) {
    final activeIndex =
        _activeIndex != null &&
            _activeIndex! >= 0 &&
            _activeIndex! < widget.metrics.length
        ? _activeIndex
        : null;
    final activeMetric = activeIndex == null
        ? null
        : widget.metrics[activeIndex];
    final visibleIndexes = [
      for (var index = 0; index < widget.metrics.length; index++)
        if (index != activeIndex) index,
    ];

    return SizedBox(
      width: double.infinity,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        alignment: Alignment.topCenter,
        child: Column(
          children: [
            if (activeMetric != null) ...[
              _AnimatedDashboardMetricCard(
                key: ValueKey('expanded-$activeIndex'),
                metric: activeMetric,
                expanded: true,
                onTap: () => setState(() => _activeIndex = null),
              ),
              const SizedBox(height: 12),
            ],
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 630 ? 3 : 2;
                const gap = 12.0;
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final index in visibleIndexes)
                      SizedBox(
                        width: width,
                        child: _AnimatedDashboardMetricCard(
                          key: ValueKey('metric-$index'),
                          metric: widget.metrics[index],
                          compact: activeMetric != null,
                          onTap: () => setState(() => _activeIndex = index),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedDashboardMetricCard extends StatefulWidget {
  const _AnimatedDashboardMetricCard({
    super.key,
    required this.metric,
    required this.onTap,
    this.expanded = false,
    this.compact = false,
  });

  final DashboardMetricData metric;
  final VoidCallback onTap;
  final bool expanded;
  final bool compact;

  @override
  State<_AnimatedDashboardMetricCard> createState() =>
      _AnimatedDashboardMetricCardState();
}

class _AnimatedDashboardMetricCardState
    extends State<_AnimatedDashboardMetricCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final height = widget.expanded ? 190.0 : (widget.compact ? 108.0 : 132.0);
    final radius = widget.expanded ? 32.0 : 26.0;
    final valueStyle = widget.expanded
        ? AppText.displaySm(color: Colors.white).copyWith(fontSize: 24)
        : AppText.titleMd(color: Colors.white).copyWith(
            fontSize: widget.compact ? 12 : 16,
            fontWeight: FontWeight.w700,
          );
    final labelStyle = AppText.bodyMd(color: Colors.white).copyWith(
      fontSize: widget.expanded ? 22 : (widget.compact ? 11 : 15),
      fontWeight: FontWeight.w600,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutBack,
          height: height,
          padding: EdgeInsets.all(widget.expanded ? 22 : 16),
          transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
          decoration: BoxDecoration(
            color: widget.metric.color,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: widget.metric.color.withValues(
                  alpha: _hovered ? 0.34 : 0.22,
                ),
                blurRadius: _hovered ? 24 : 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    widget.metric.icon,
                    color: Colors.white,
                    size: widget.expanded ? 42 : (widget.compact ? 21 : 28),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: Icon(
                        widget.expanded ? Icons.close : Icons.more_horiz,
                        color: Colors.white,
                        size: widget.expanded ? 19 : 17,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                widget.metric.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
              const SizedBox(height: 3),
              Text(
                widget.metric.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MetricCard extends StatefulWidget {
  const MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  State<MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<MetricCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: _isHovered
                  ? widget.color.withValues(alpha: 0.4)
                  : scheme.outlineVariant,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _isHovered
                            ? widget.color.withValues(alpha: 0.18)
                            : widget.color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(widget.icon, color: widget.color, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.label,
                  style: AppText.bodyMd(
                    color: scheme.onSurfaceVariant,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.displaySm(color: scheme.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.account, this.onDelete});

  final SchoolAccount account;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                child: Icon(
                  financeIcon(account.iconKey),
                  size: 19,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  account.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete account',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            money(account.balance),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.displaySm(),
          ),
          const SizedBox(height: 3),
          Text(
            account.kind,
            style: AppText.bodySm(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, required this.accounts});

  final LedgerEntry entry;
  final List<SchoolAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final color = _entryTypeColor(entry.type);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          foregroundColor: color,
          child: Icon(_entryTypeIcon(entry.type)),
        ),
        title: Text(
          entry.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${entry.category} - ${accountName(entry.accountId, accounts)} - ${shortDateTime(entry.createdAt)}',
        ),
        trailing: Text(
          _entrySignedAmount(entry),
          style: TextStyle(fontWeight: FontWeight.w800, color: color),
        ),
      ),
    );
  }
}
