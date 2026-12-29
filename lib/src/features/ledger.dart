part of 'home_shell.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({
    super.key,
    required this.repository,
    required this.selectedEntryId,
    required this.hasInspector,
    required this.onEntrySelected,
  });

  final FinanceRepository repository;
  final String? selectedEntryId;
  final bool hasInspector;
  final ValueChanged<LedgerEntry> onEntrySelected;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final descriptionSearchController = TextEditingController();
  ReportPeriod selectedPeriod = ReportPeriod.month;
  DateTime selectedDay = DateTime.now();
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  int selectedYear = DateTime.now().year;
  String selectedTypeFilter = 'all';
  String selectedCategoryFilter = 'all';
  String descriptionSearch = '';

  @override
  void dispose() {
    descriptionSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleEntries = widget.repository.entries;
    final selectedLedgerType = ledgerEntryTypeForName(selectedTypeFilter);
    final visibleCategoryNames = visibleEntries
        .where(
          (entry) =>
              selectedLedgerType == null || entry.type == selectedLedgerType,
        )
        .map((entry) => entry.category)
        .toSet();
    final categoryOptions =
        widget.repository.categories
            .where(
              (category) =>
                  (selectedLedgerType == null ||
                      category.type == selectedLedgerType) &&
                  widget.repository.canUseCategory(category) &&
                  visibleCategoryNames.contains(category.name),
            )
            .map((category) => category.name)
            .toSet()
            .toList()
          ..sort(
            (left, right) => left.toLowerCase().compareTo(right.toLowerCase()),
          );
    final effectiveCategoryFilter =
        categoryOptions.contains(selectedCategoryFilter)
        ? selectedCategoryFilter
        : 'all';
    final normalizedSearch = descriptionSearch.trim().toLowerCase();
    final entries = visibleEntries.where((entry) {
      final matchesPeriod = switch (selectedPeriod) {
        ReportPeriod.day =>
          entry.createdAt.year == selectedDay.year &&
              entry.createdAt.month == selectedDay.month &&
              entry.createdAt.day == selectedDay.day,
        ReportPeriod.month =>
          entry.createdAt.year == selectedMonth.year &&
              entry.createdAt.month == selectedMonth.month,
        ReportPeriod.year => entry.createdAt.year == selectedYear,
      };
      final matchesType =
          selectedTypeFilter == 'all' || entry.type.name == selectedTypeFilter;
      final matchesCategory =
          effectiveCategoryFilter == 'all' ||
          entry.category == effectiveCategoryFilter;
      final matchesDescription =
          normalizedSearch.isEmpty ||
          entry.description.toLowerCase().contains(normalizedSearch);
      return matchesPeriod &&
          matchesType &&
          matchesCategory &&
          matchesDescription;
    }).toList();
    return _CompactLedger(
      repository: widget.repository,
      entries: entries,
      selectedEntryId: widget.selectedEntryId,
      period: selectedPeriod,
      selectedDay: selectedDay,
      selectedMonth: selectedMonth,
      selectedYear: selectedYear,
      selectedTypeFilter: selectedTypeFilter,
      selectedCategoryFilter: effectiveCategoryFilter,
      categoryOptions: categoryOptions,
      descriptionSearchController: descriptionSearchController,
      descriptionSearch: descriptionSearch,
      onPeriodChanged: (period) => setState(() => selectedPeriod = period),
      onChoosePeriod: _choosePeriod,
      onPrevPeriod: () => setState(() {
        switch (selectedPeriod) {
          case ReportPeriod.day:
            selectedDay = selectedDay.subtract(const Duration(days: 1));
          case ReportPeriod.month:
            selectedMonth = DateTime(
              selectedMonth.year,
              selectedMonth.month - 1,
            );
          case ReportPeriod.year:
            selectedYear--;
        }
      }),
      onNextPeriod: () => setState(() {
        switch (selectedPeriod) {
          case ReportPeriod.day:
            selectedDay = selectedDay.add(const Duration(days: 1));
          case ReportPeriod.month:
            selectedMonth = DateTime(
              selectedMonth.year,
              selectedMonth.month + 1,
            );
          case ReportPeriod.year:
            selectedYear++;
        }
      }),
      onTypeFilterChanged: (value) =>
          setState(() => selectedTypeFilter = value),
      onCategoryFilterChanged: (value) =>
          setState(() => selectedCategoryFilter = value),
      onDescriptionSearchChanged: (value) =>
          setState(() => descriptionSearch = value),
      onClearDescriptionSearch: () => setState(() {
        descriptionSearchController.clear();
        descriptionSearch = '';
      }),
      onClearFilters: () => setState(() {
        selectedTypeFilter = 'all';
        selectedCategoryFilter = 'all';
      }),
      onEntrySelected: (entry) {
        widget.onEntrySelected(entry);
        if (!widget.hasInspector) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TransactionDetailsScreen(
                entry: entry,
                repository: widget.repository,
              ),
            ),
          );
        }
      },
      onNewEntry: widget.repository.can(AppPermission.createEntries)
          ? () => showEntryDialog(context, widget.repository)
          : null,
    );
  }

  Future<void> _choosePeriod() async {
    switch (selectedPeriod) {
      case ReportPeriod.day:
        final result = await showDialog<DateTime>(
          context: context,
          builder: (context) => _LedgerDayPicker(initial: selectedDay),
        );
        if (result != null) setState(() => selectedDay = result);
        return;
      case ReportPeriod.month:
        final result = await showDialog<DateTime>(
          context: context,
          builder: (context) => _LedgerMonthPicker(initial: selectedMonth),
        );
        if (result != null) setState(() => selectedMonth = result);
        return;
      case ReportPeriod.year:
        final years = reportYears(widget.repository.entries);
        final result = await showDialog<int>(
          context: context,
          builder: (context) =>
              _LedgerYearPicker(initial: selectedYear, years: years),
        );
        if (result != null) setState(() => selectedYear = result);
        return;
    }
  }
}

class _NewEntryButton extends StatefulWidget {
  const _NewEntryButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_NewEntryButton> createState() => _NewEntryButtonState();
}

class _NewEntryButtonState extends State<_NewEntryButton> {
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
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(10),
            splashColor: scheme.onPrimary.withValues(alpha: 0.16),
            highlightColor: scheme.onPrimary.withValues(alpha: 0.08),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, size: 22, color: scheme.onPrimary),
                const SizedBox(height: 2),
                Text(
                  'New Entry',
                  style: AppText.bodySm(
                    color: scheme.onPrimary,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactLedger extends StatefulWidget {
  const _CompactLedger({
    required this.repository,
    required this.entries,
    required this.selectedEntryId,
    required this.period,
    required this.selectedDay,
    required this.selectedMonth,
    required this.selectedYear,
    required this.selectedTypeFilter,
    required this.selectedCategoryFilter,
    required this.categoryOptions,
    required this.descriptionSearchController,
    required this.descriptionSearch,
    required this.onPeriodChanged,
    required this.onChoosePeriod,
    required this.onPrevPeriod,
    required this.onNextPeriod,
    required this.onTypeFilterChanged,
    required this.onCategoryFilterChanged,
    required this.onDescriptionSearchChanged,
    required this.onClearDescriptionSearch,
    required this.onClearFilters,
    required this.onEntrySelected,
    required this.onNewEntry,
  });

  final FinanceRepository repository;
  final List<LedgerEntry> entries;
  final String? selectedEntryId;
  final ReportPeriod period;
  final DateTime selectedDay;
  final DateTime selectedMonth;
  final int selectedYear;
  final String selectedTypeFilter;
  final String selectedCategoryFilter;
  final List<String> categoryOptions;
  final TextEditingController descriptionSearchController;
  final String descriptionSearch;
  final ValueChanged<ReportPeriod> onPeriodChanged;
  final VoidCallback onChoosePeriod;
  final VoidCallback onPrevPeriod;
  final VoidCallback onNextPeriod;
  final ValueChanged<String> onTypeFilterChanged;
  final ValueChanged<String> onCategoryFilterChanged;
  final ValueChanged<String> onDescriptionSearchChanged;
  final VoidCallback onClearDescriptionSearch;
  final VoidCallback onClearFilters;
  final ValueChanged<LedgerEntry> onEntrySelected;
  final VoidCallback? onNewEntry;

  @override
  State<_CompactLedger> createState() => _CompactLedgerState();
}

class _CompactLedgerState extends State<_CompactLedger> {
  @override
  Widget build(BuildContext context) {
    final repository = widget.repository;
    final entries = widget.entries;
    final selectedEntryId = widget.selectedEntryId;
    final period = widget.period;
    final selectedDay = widget.selectedDay;
    final selectedMonth = widget.selectedMonth;
    final selectedYear = widget.selectedYear;
    final selectedTypeFilter = widget.selectedTypeFilter;
    final selectedCategoryFilter = widget.selectedCategoryFilter;
    final categoryOptions = widget.categoryOptions;
    final descriptionSearchController = widget.descriptionSearchController;
    final descriptionSearch = widget.descriptionSearch;
    final onPeriodChanged = widget.onPeriodChanged;
    final onTypeFilterChanged = widget.onTypeFilterChanged;
    final onCategoryFilterChanged = widget.onCategoryFilterChanged;
    final onDescriptionSearchChanged = widget.onDescriptionSearchChanged;
    final onClearDescriptionSearch = widget.onClearDescriptionSearch;
    final onClearFilters = widget.onClearFilters;
    final onEntrySelected = widget.onEntrySelected;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Period label
    String periodLabel = switch (period) {
      ReportPeriod.day => shortDate(selectedDay),
      ReportPeriod.month =>
        '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
      ReportPeriod.year => '$selectedYear',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: title + entry count
          Row(
            children: [
              Expanded(
                child: Text(
                  'Transactions',
                  style: AppText.titleLg(color: scheme.onSurface),
                ),
              ),
              Text(
                '${entries.length} entries',
                style: AppText.bodyMd(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Period tabs + date navigator + New Entry button as one block
          SizedBox(
            height: 88,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left: period tabs stacked above date navigator
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Period tab strip
                      Container(
                        height: 40,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          border: Border.all(color: scheme.outlineVariant),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          children: [
                            for (final (p, label) in [
                              (ReportPeriod.day, 'Day'),
                              (ReportPeriod.month, 'Month'),
                              (ReportPeriod.year, 'Year'),
                            ])
                              Expanded(
                                child: ScaleOnPress(
                                  scale: 0.92,
                                  child: GestureDetector(
                                    onTap: () => onPeriodChanged(p),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 150,
                                      ),
                                      decoration: BoxDecoration(
                                        color: period == p
                                            ? scheme.surface
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(7),
                                        boxShadow: period == p
                                            ? [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.06),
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
                                                color: period == p
                                                    ? scheme.primary
                                                    : scheme.onSurfaceVariant,
                                              ).copyWith(
                                                fontWeight: period == p
                                                    ? FontWeight.w600
                                                    : FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Date navigator
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            border: Border.all(color: scheme.outlineVariant),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 36,
                                child: IconButton(
                                  onPressed: widget.onPrevPeriod,
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Previous',
                                  icon: Icon(
                                    Icons.chevron_left_rounded,
                                    size: 20,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: widget.onChoosePeriod,
                                  borderRadius: BorderRadius.circular(6),
                                  child: Center(
                                    child: Text(
                                      periodLabel,
                                      style: AppText.titleMd(
                                        color: scheme.onSurface,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 36,
                                child: IconButton(
                                  onPressed: widget.onNextPeriod,
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Next',
                                  icon: Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Right: New Entry button spanning full height
                if (widget.onNewEntry != null) ...[
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 130,
                    child: _NewEntryButton(onTap: widget.onNewEntry!),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Filters + search
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 580;
              final hasFilters =
                  selectedTypeFilter != 'all' ||
                  selectedCategoryFilter != 'all';
              final typeFilter = _FilterPill(
                key: const Key('ledger_type_filter'),
                label: 'Type',
                icon: Icons.swap_vert_rounded,
                value: selectedTypeFilter,
                options: const {
                  'all': 'All types',
                  'income': 'Income',
                  'expense': 'Expense',
                  'investment': 'Investment',
                  'refund': 'Refund',
                },
                onChanged: onTypeFilterChanged,
              );
              final categoryFilter = _FilterPill(
                key: const Key('ledger_category_filter'),
                label: 'Category',
                icon: Icons.category_outlined,
                value: selectedCategoryFilter,
                options: {
                  'all': 'All categories',
                  for (final cat in categoryOptions) cat: cat,
                },
                onChanged: onCategoryFilterChanged,
              );
              final searchField = SizedBox(
                height: 38,
                child: TextField(
                  key: const Key('ledger_description_search'),
                  controller: descriptionSearchController,
                  textInputAction: TextInputAction.search,
                  onChanged: onDescriptionSearchChanged,
                  style: AppText.bodyMd(color: scheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search…',
                    hintStyle: AppText.bodyMd(color: scheme.onSurfaceVariant),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: scheme.onSurfaceVariant,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 38,
                    ),
                    suffixIcon: descriptionSearch.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: onClearDescriptionSearch,
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    filled: true,
                    fillColor: scheme.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: scheme.primary, width: 1.5),
                    ),
                  ),
                ),
              );
              final clearBtn = hasFilters
                  ? Tooltip(
                      message: 'Clear filters',
                      child: InkWell(
                        onTap: onClearFilters,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(7),
                          child: Icon(
                            Icons.filter_alt_off_outlined,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink();

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        typeFilter,
                        const SizedBox(width: 6),
                        categoryFilter,
                        const SizedBox(width: 4),
                        clearBtn,
                      ],
                    ),
                    const SizedBox(height: 6),
                    searchField,
                  ],
                );
              }
              return Row(
                children: [
                  typeFilter,
                  const SizedBox(width: 6),
                  categoryFilter,
                  const SizedBox(width: 6),
                  Expanded(child: searchField),
                  const SizedBox(width: 4),
                  clearBtn,
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: scheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: entries.isEmpty
                  ? Center(
                      child: Text(
                        selectedTypeFilter != 'all' ||
                                selectedCategoryFilter != 'all' ||
                                descriptionSearch.trim().isNotEmpty
                            ? 'No transactions match these filters'
                            : 'No transactions in this period',
                        style: AppText.bodyMd(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.sizeOf(context).width < 900 ? 90 : 0,
                      ),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, indent: 72),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return _CompactLedgerRow(
                          entry: entry,
                          repository: repository,
                          selected: entry.id == selectedEntryId,
                          onTap: () => onEntrySelected(entry),
                          onDoubleTap:
                              repository.canModifyEntry(
                                entry,
                                AppPermission.editEntries,
                              )
                              ? () => showEntryDialog(
                                  context,
                                  repository,
                                  entry: entry,
                                )
                              : null,
                          onDelete:
                              repository.canModifyEntry(
                                entry,
                                AppPermission.deleteEntries,
                              )
                              ? () => deleteLedgerEntry(
                                  context,
                                  repository,
                                  entry,
                                )
                              : null,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isActive = value != 'all';
    final displayLabel = isActive ? (options[value] ?? label) : label;
    final activeColor = scheme.primary;
    final inactiveColor = scheme.onSurfaceVariant;
    return ScaleOnPress(
      child: PopupMenuButton<String>(
        initialValue: value,
        onSelected: onChanged,
        tooltip: '',
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        constraints: const BoxConstraints(minWidth: 160),
        itemBuilder: (_) => [
          for (final opt in options.entries)
            PopupMenuItem<String>(
              value: opt.key,
              height: 40,
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    child: opt.key == value
                        ? Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: scheme.primary,
                          )
                        : null,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      opt.value,
                      style: AppText.bodyMd(color: scheme.onSurface),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isActive
                ? activeColor.withValues(alpha: 0.08)
                : scheme.surfaceContainerLow,
            border: Border.all(
              color: isActive ? activeColor : scheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isActive ? activeColor : inactiveColor,
              ),
              const SizedBox(width: 6),
              Text(
                displayLabel,
                style:
                    AppText.bodySm(
                      color: isActive ? activeColor : inactiveColor,
                    ).copyWith(
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(width: 3),
              Icon(
                Icons.expand_more_rounded,
                size: 14,
                color: isActive ? activeColor : inactiveColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactLedgerRow extends StatefulWidget {
  const _CompactLedgerRow({
    required this.entry,
    required this.repository,
    required this.selected,
    required this.onTap,
    required this.onDoubleTap,
    required this.onDelete,
  });

  final LedgerEntry entry;
  final FinanceRepository repository;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onDelete;

  @override
  State<_CompactLedgerRow> createState() => _CompactLedgerRowState();
}

class _CompactLedgerRowState extends State<_CompactLedgerRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final repository = widget.repository;
    final color = _entryTypeColor(entry.type);
    final icon = _entryTypeIcon(entry.type);
    final signedAmount = _entrySignedAmount(entry);
    final postedBy = entry.createdBy.trim().isEmpty
        ? 'Unknown'
        : entry.createdBy.trim();
    final description = entry.description.trim().isEmpty
        ? 'No description'
        : entry.description.trim();
    final studentLabel = _entryStudentLabel(entry, repository);
    final categoryLine = studentLabel == null
        ? entry.category
        : '${entry.category} - $studentLabel';

    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: ScaleOnPress(
        scale: 0.98,
        child: Material(
          color: widget.selected
              ? primary.withValues(alpha: 0.10)
              : Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onDoubleTap: widget.onDoubleTap,
            hoverColor: theme.colorScheme.surfaceContainerLow,
            child: SizedBox(
              height: 92,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: _isHovered
                            ? color.withValues(alpha: 0.18)
                            : color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(icon, size: 21, color: color),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.titleLg(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            categoryLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyMd(
                              color: theme.colorScheme.onSurfaceVariant,
                            ).copyWith(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${shortDateTime(entry.createdAt)} · $postedBy',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodySm(
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: Text(
                        signedAmount,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppText.titleLg(
                          color: color,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (widget.onDelete != null) ...[
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'Delete ledger entry',
                        visualDensity: VisualDensity.compact,
                        color: colorExpense,
                        onPressed: widget.onDelete,
                        icon: const Icon(Icons.delete_outline, size: 19),
                      ),
                    ],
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
