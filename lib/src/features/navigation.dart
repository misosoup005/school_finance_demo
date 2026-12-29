part of 'home_shell.dart';

class MobileGlassNav extends StatelessWidget {
  const MobileGlassNav({
    super.key,
    required this.selectedIndex,
    required this.visibleIndices,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<int> visibleIndices;

  final ValueChanged<int> onSelected;

  static const items = [
    (Icons.home_rounded, Icons.home_outlined, 'Home'),
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Ledger'),
    (Icons.donut_large_rounded, Icons.pie_chart_outline, 'Reports'),
    (Icons.people_rounded, Icons.people_outline, 'Students'),
    (Icons.tune_rounded, Icons.tune_outlined, 'Setup'),
    (
      Icons.admin_panel_settings_rounded,
      Icons.admin_panel_settings_outlined,
      'Perms',
    ),
    (Icons.history_rounded, Icons.history_outlined, 'Audit'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBackdrop = Theme.of(context).scaffoldBackgroundColor;
    return ColoredBox(
      color: barBackdrop,
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: Container(
          height: 76,
          decoration: BoxDecoration(
            color: barBackdrop,
            borderRadius: BorderRadius.circular(28),
            boxShadow: isDark
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xff1c1c1e).withValues(alpha: 0.82)
                      : Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xff3f3f46).withValues(alpha: 0.75)
                        : Colors.white.withValues(alpha: 0.8),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    for (final index in visibleIndices)
                      Expanded(
                        child: _MobileGlassNavItem(
                          icon: selectedIndex == index
                              ? items[index].$1
                              : items[index].$2,
                          label: items[index].$3,
                          selected: selectedIndex == index,
                          onTap: () => onSelected(index),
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

class _MobileGlassNavItem extends StatelessWidget {
  const _MobileGlassNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xff6b20d9);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveColor = isDark
        ? const Color(0xffa1a1aa)
        : const Color(0xff1d1d1f);
    return ScaleOnPress(
      scale: 0.94,
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(23),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                height: 64,
                decoration: BoxDecoration(
                  color: selected
                      ? (isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : Colors.white.withValues(alpha: 0.58))
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(23),
                  border: selected
                      ? Border.all(
                          color: isDark
                              ? const Color(0xff52525b).withValues(alpha: 0.8)
                              : Colors.white.withValues(alpha: 0.88),
                        )
                      : null,
                  boxShadow: selected && !isDark
                      ? const [
                          BoxShadow(
                            color: Color(0x17000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedScale(
                      duration: const Duration(milliseconds: 240),
                      scale: selected ? 1.08 : 1,
                      child: Icon(
                        icon,
                        size: 24,
                        color: selected ? accent : inactiveColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      style:
                          AppText.micro(
                            color: selected ? accent : inactiveColor,
                          ).copyWith(
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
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

class LiquidBackdrop extends StatelessWidget {
  const LiquidBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff111111) : const Color(0xfff7f8fa),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 8,
    this.tint = Colors.white,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : tint,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0f000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: child,
    );
  }
}

class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({
    super.key,
    required this.selectedIndex,
    required this.visibleIndices,
    required this.onSelected,
    required this.currentUser,
    required this.onSwitchRole,
  });

  final int selectedIndex;
  final List<int> visibleIndices;
  final ValueChanged<int> onSelected;

  final String currentUser;

  final VoidCallback onSwitchRole;

  static const items = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
    (Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Ledger'),
    (Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Reports'),
    (Icons.people_outline, Icons.people_rounded, 'Students'),
    (Icons.tune_outlined, Icons.tune_rounded, 'Setup'),
    (
      Icons.admin_panel_settings_outlined,
      Icons.admin_panel_settings_rounded,
      'Permissions',
    ),
    (Icons.history_outlined, Icons.history_rounded, 'Audit'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                const _BrandMark(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alderwick Academy',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.titleMd(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'Finance portal',
                        style: AppText.bodySm(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                for (final index in visibleIndices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: _SidebarItem(
                      icon: selectedIndex == index
                          ? items[index].$2
                          : items[index].$1,
                      label: items[index].$3,
                      selected: selectedIndex == index,
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 20),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colorWarning,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentUser,
                        style: AppText.titleSm(
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Demo · Switch role',
                        style: AppText.caption(
                          color: colorWarning,
                        ).copyWith(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Switch demo role',
                  onPressed: onSwitchRole,
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: Icon(
                    Icons.switch_account_outlined,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xff116458),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.forest_rounded,
        color: Colors.white,
        semanticLabel: 'Alderwick Academy',
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: widget.selected
            ? primary.withValues(alpha: 0.08)
            : _isHovered
            ? theme.colorScheme.onSurface.withValues(alpha: 0.04)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: widget.onTap,
          onHover: (hovered) => setState(() => _isHovered = hovered),
          borderRadius: BorderRadius.circular(10),
          hoverColor: Colors.transparent,
          child: SizedBox(
            height: 40,
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: widget.selected ? 3 : 0,
                  height: widget.selected ? 16 : 0,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: widget.selected ? 9 : 12,
                ),
                Icon(
                  widget.icon,
                  size: 18,
                  color: widget.selected
                      ? primary
                      : _isHovered
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  style:
                      AppText.bodyLg(
                        color: widget.selected
                            ? primary
                            : _isHovered
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ).copyWith(
                        fontWeight: widget.selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                  child: Text(widget.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({
    super.key,
    required this.title,
    required this.subtitle,

    this.onNewEntry,
    this.onSwitchRole,
    this.actions = const [],
  });

  final String title;
  final String subtitle;

  final VoidCallback? onNewEntry;
  final VoidCallback? onSwitchRole;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        if (compact) {
          return Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                const _BrandMark(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.titleLg(color: scheme.onSurface),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),

                if (onNewEntry != null) ...[
                  const SizedBox(width: 4),
                  GlowNewEntryButton(onPressed: onNewEntry!, compact: true),
                ],
                if (onSwitchRole != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onSwitchRole,
                    tooltip: 'Switch demo role',
                    icon: Icon(
                      Icons.switch_account_outlined,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return Container(
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 36),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.displaySm(color: scheme.onSurface),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyLg(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (onSwitchRole != null)
                IconButton(
                  onPressed: onSwitchRole,
                  tooltip: 'Switch demo role',
                  icon: const Icon(Icons.switch_account_outlined),
                ),
              ...actions,
              if (onNewEntry != null)
                GlowNewEntryButton(onPressed: onNewEntry!, compact: false),
            ],
          ),
        );
      },
    );
  }
}

class GlowNewEntryButton extends StatefulWidget {
  const GlowNewEntryButton({
    super.key,
    required this.onPressed,
    required this.compact,
  });

  final VoidCallback onPressed;
  final bool compact;

  @override
  State<GlowNewEntryButton> createState() => _GlowNewEntryButtonState();
}

class _GlowNewEntryButtonState extends State<GlowNewEntryButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _isHovered
                ? [scheme.primary.withValues(alpha: 0.95), scheme.primary]
                : [scheme.primary, scheme.primary.withValues(alpha: 0.88)],
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: _isHovered ? 0.32 : 0.15),
              blurRadius: _isHovered ? 8 : 4,
              offset: Offset(0, _isHovered ? 4 : 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(10),
            splashColor: scheme.onPrimary.withValues(alpha: 0.16),
            highlightColor: scheme.onPrimary.withValues(alpha: 0.08),
            child: Container(
              height: 44,
              padding: widget.compact
                  ? const EdgeInsets.symmetric(horizontal: 18)
                  : const EdgeInsets.fromLTRB(18, 0, 22, 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: widget.compact ? 20 : 18,
                    color: scheme.onPrimary,
                  ),
                  if (!widget.compact) ...[
                    const SizedBox(width: 8),
                    Text(
                      'New Entry',
                      style: AppText.bodySm(
                        color: scheme.onPrimary,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
