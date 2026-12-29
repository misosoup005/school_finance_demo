part of 'home_shell.dart';

const financeIcons = <String, IconData>{
  'cash': Icons.payments,
  'wallet': Icons.account_balance_wallet,
  'money': Icons.attach_money,
  'coins': Icons.monetization_on,
  'money_bag': Icons.savings,
  'bank': Icons.account_balance,
  'card': Icons.credit_card,
  'receipt': Icons.receipt_long,
  'hand_money': Icons.volunteer_activism,
  'growth': Icons.trending_up,
  'school': Icons.school,
  'transfer': Icons.currency_exchange,
  'mobile': Icons.phone_iphone,
  'fund': Icons.pie_chart,
  'deposit': Icons.system_update_alt,
  'tuition': Icons.menu_book,
  'books': Icons.auto_stories,
  'library': Icons.local_library,
  'exam': Icons.quiz,
  'assignment': Icons.assignment,
  'classroom': Icons.class_,
  'graduation': Icons.school,
  'students': Icons.groups,
  'student': Icons.person,
  'childcare': Icons.child_care,
  'parents': Icons.family_restroom,
  'teacher': Icons.co_present,
  'staff': Icons.badge,
  'lab': Icons.science,
  'math': Icons.calculate,
  'art': Icons.palette,
  'music': Icons.music_note,
  'language': Icons.language,
  'computer_lab': Icons.computer,
  'uniform': Icons.checkroom,
  'ferry': Icons.directions_boat,
  'school_bus': Icons.directions_bus,
  'hostel': Icons.apartment,
  'dormitory': Icons.home_work,
  'meals': Icons.restaurant_menu,
  'stationery': Icons.edit_note,
  'supplies': Icons.inventory_2,
  'printing': Icons.print,
  'salary': Icons.badge,
  'facility': Icons.business,
  'building': Icons.apartment,
  'repairs': Icons.construction,
  'engineering': Icons.engineering,
  'utility': Icons.bolt,
  'water': Icons.water_drop,
  'internet': Icons.wifi,
  'marketing': Icons.campaign,
  'sports': Icons.sports_soccer,
  'activity': Icons.sports_basketball,
  'event': Icons.event,
  'medical': Icons.medical_services,
  'health': Icons.health_and_safety,
  'security': Icons.security,
  'cleaning': Icons.cleaning_services,
  'food': Icons.restaurant,
  'maintenance': Icons.handyman,
  'transport': Icons.directions_bus,
  'technology': Icons.computer,
};

const monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

IconData financeIcon(String key) => financeIcons[key] ?? Icons.payments;

String paidMonthsLabel(List<int> months, {int? fallbackYear}) {
  if (months.isEmpty) return '';
  final sorted = [...months]..sort();
  return sorted
      .map((value) {
        if (value >= 100001 || fallbackYear != null) {
          final month = feeMonthDate(
            value,
            fallbackYear: fallbackYear ?? DateTime.now().year,
          );
          return '${monthNames[month.month - 1]} ${month.year}';
        }
        return value >= 1 && value <= 12 ? monthNames[value - 1] : '$value';
      })
      .join(', ');
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final heading = Text(
      title,
      style: AppText.titleLg(color: Theme.of(context).colorScheme.onSurface),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (action == null) return heading;
          if (constraints.maxWidth < 480) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [heading, const SizedBox(height: 8), action!],
            );
          }
          return Row(
            children: [
              Expanded(child: heading),
              action!,
            ],
          );
        },
      ),
    );
  }
}

class _RestrictedValueBlock extends StatelessWidget {
  const _RestrictedValueBlock();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 86,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xffe5e7eb),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xffcfd4dc)),
      ),
    );
  }
}

class GridWrap extends StatelessWidget {
  const GridWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 620
            ? constraints.maxWidth
            : (constraints.maxWidth - 24) / 3;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class SummaryGrid extends StatelessWidget {
  const SummaryGrid({
    super.key,
    required this.children,
    this.desktopColumns = 3,
    this.tabletColumns = 2,
    this.mobileColumns = 1,
  });

  final List<Widget> children;
  final int desktopColumns;
  final int tabletColumns;
  final int mobileColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? desktopColumns
            : constraints.maxWidth >= 560
            ? tabletColumns
            : mobileColumns;
        final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

Widget iconPicker({
  required String selectedKey,
  required ValueChanged<String> onSelected,
}) {
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final entry in financeIcons.entries)
        IconButton.filledTonal(
          key: ValueKey(entry.key),
          tooltip: entry.key.replaceAll('_', ' '),
          isSelected: selectedKey == entry.key,
          onPressed: () => onSelected(entry.key),
          icon: Icon(entry.value),
        ),
    ],
  );
}

void showErrorMessage(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(error.toString()),
      backgroundColor: const Color(0xffa54c3d),
    ),
  );
}

class ScaleOnPress extends StatefulWidget {
  const ScaleOnPress({super.key, required this.child, this.scale = 0.96});

  final Widget child;
  final double scale;

  @override
  State<ScaleOnPress> createState() => _ScaleOnPressState();
}

class _ScaleOnPressState extends State<ScaleOnPress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: widget.scale,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _controller.animateTo(
        widget.scale,
        duration: const Duration(milliseconds: 40),
        curve: Curves.easeOut,
      ),
      onPointerUp: (_) => _controller.animateTo(
        1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      ),
      onPointerCancel: (_) => _controller.animateTo(
        1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      ),
      child: ScaleTransition(scale: _controller, child: widget.child),
    );
  }
}

class SlidingPanel extends StatefulWidget {
  const SlidingPanel({super.key, required this.child, required this.visible});

  final Widget child;
  final bool visible;

  @override
  State<SlidingPanel> createState() => _SlidingPanelState();
}

class _SlidingPanelState extends State<SlidingPanel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    if (widget.visible) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant SlidingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      if (widget.visible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        if (_controller.isDismissed) return const SizedBox.shrink();
        return SizeTransition(
          axis: Axis.horizontal,
          alignment: Alignment.centerRight,
          sizeFactor: _controller.drive(CurveTween(curve: Curves.easeOutCubic)),
          child: child,
        );
      },
    );
  }
}

class _DialogSection extends StatelessWidget {
  const _DialogSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                title,
                style: AppText.titleMd(color: scheme.onSurface),
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class FadeIn extends StatefulWidget {
  const FadeIn({super.key, required this.child, this.duration});

  final Widget child;
  final Duration? duration;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration ?? const Duration(milliseconds: 280),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: widget.child,
    );
  }
}

class GlowFloatingActionButton extends StatefulWidget {
  const GlowFloatingActionButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<GlowFloatingActionButton> createState() =>
      _GlowFloatingActionButtonState();
}

class _GlowFloatingActionButtonState extends State<GlowFloatingActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return ScaleOnPress(
      scale: 0.94,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: _isHovered
                  ? [const Color(0xff0ea5e9), const Color(0xff0175c2)]
                  : [const Color(0xff0175c2), const Color(0xff0ea5e9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xff0175c2,
                ).withValues(alpha: _isHovered ? 0.45 : 0.28),
                blurRadius: _isHovered ? 20 : 10,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(28),
              splashColor: Colors.white.withValues(alpha: 0.2),
              highlightColor: Colors.white.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      size: 22,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'New Entry',
                      style: AppText.bodyLg(color: Colors.white).copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
