part of 'home_shell.dart';

class DesktopInspector extends StatefulWidget {
  const DesktopInspector({
    super.key,
    required this.entry,
    required this.repository,
    this.showHeader = true,
    this.onDeleted,
    this.onClosed,
  });

  final LedgerEntry? entry;
  final FinanceRepository repository;
  final bool showHeader;
  final VoidCallback? onDeleted;
  final VoidCallback? onClosed;

  @override
  State<DesktopInspector> createState() => _DesktopInspectorState();
}

class _DesktopInspectorState extends State<DesktopInspector> {
  double _width = 360;
  static const _minWidth = 280.0;
  static const _maxWidth = 640.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entry = widget.entry;
    final repository = widget.repository;

    Widget content = entry == null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 36,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Select a ledger entry\nto inspect its details.',
                    textAlign: TextAlign.center,
                    style: AppText.bodyMd(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showHeader)
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    border: Border(
                      bottom: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Entry Details',
                          style: AppText.titleMd(color: scheme.onSurface),
                        ),
                      ),
                      if (widget.onClosed != null)
                        IconButton(
                          tooltip: 'Close panel',
                          onPressed: widget.onClosed,
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
                  children: [
                    _InspectorHero(entry: entry),
                    const SizedBox(height: 14),

                    _InspectorSection(
                      title: 'Record',
                      children: [
                        _InspectorRow(
                          label: 'Posted By',
                          value: entry.createdBy.trim().isEmpty
                              ? 'Unknown'
                              : entry.createdBy,
                        ),
                        _InspectorRow(
                          label: 'Date',
                          value: shortDateTime(entry.createdAt),
                        ),
                        _InspectorRow(
                          label: 'Entry ID',
                          value: entry.id,
                          mono: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    _InspectorSection(
                      title: 'Transaction',
                      children: [
                        _InspectorRow(
                          label: 'Type',
                          value: _entryTypeLabel(entry.type),
                          valueColor: _entryTypeColor(entry.type),
                        ),
                        _InspectorRow(label: 'Category', value: entry.category),
                        _InspectorRow(
                          label: 'Account',
                          value: accountName(
                            entry.accountId,
                            repository.accounts,
                          ),
                        ),
                        if (entry.targetAccountId != null)
                          _InspectorRow(
                            label: 'To Account',
                            value: accountName(
                              entry.targetAccountId!,
                              repository.accounts,
                            ),
                          ),
                        _InspectorRow(
                          label: 'Payment',
                          value:
                              entry.paymentFrequency ==
                                  PaymentFrequency.recurring
                              ? 'Recurring'
                              : 'One Time',
                        ),
                        if (entry.recurringMonths.isNotEmpty)
                          _InspectorRow(
                            label: 'Months',
                            value: paidMonthsLabel(entry.recurringMonths),
                            multiline: true,
                          ),
                        if (entry.dueDate != null)
                          _InspectorRow(
                            label: 'Due Date',
                            value: shortDate(entry.dueDate!),
                          ),
                        if (entry.voucherName.trim().isNotEmpty)
                          _InspectorRow(
                            label: 'Voucher',
                            value: entry.voucherName,
                            multiline: true,
                          ),
                      ],
                    ),

                    if (_entryStudentId(entry) case final studentId?) ...[
                      const SizedBox(height: 10),
                      Builder(
                        builder: (context) {
                          final student = repository.studentById(studentId);
                          final fallbackName = _entryStudentName(entry);
                          return _InspectorSection(
                            title: 'Student',
                            children: [
                              _InspectorRow(
                                label: 'Name',
                                value:
                                    student?.name ??
                                    fallbackName ??
                                    'Linked student',
                              ),
                              _InspectorRow(
                                label: 'Student ID',
                                value: studentId,
                              ),
                              if (student != null)
                                _InspectorRow(
                                  label: 'Grade',
                                  value: student.grade,
                                ),
                              if (student?.guardianName.isNotEmpty == true)
                                _InspectorRow(
                                  label: 'Guardian',
                                  value: student!.guardianName,
                                ),
                              if (student?.phone.isNotEmpty == true)
                                _InspectorRow(
                                  label: 'Phone',
                                  value: student!.phone,
                                ),
                            ],
                          );
                        },
                      ),
                    ],

                    if (entry.tuitionDetails case final tuition?) ...[
                      const SizedBox(height: 10),
                      _InspectorSection(
                        title: 'School Fee Payment',
                        children: [
                          _InspectorRow(
                            label: 'Amount Paid',
                            value: money(entry.amount),
                            emphasized: true,
                          ),
                          _InspectorRow(
                            label: 'Amount Due',
                            value: money(
                              repository.tuitionDueForStudent(
                                tuition.studentId,
                              ),
                            ),
                            emphasized: true,
                          ),
                          _InspectorRow(
                            label: 'Paid Months',
                            value: paidMonthsLabel(
                              tuition.paidMonths,
                              fallbackYear: entry.createdAt.year,
                            ),
                            multiline: true,
                          ),
                        ],
                      ),
                    ],

                    for (final receipt in entry.receipts)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: InkWell(
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (context) => Dialog(
                              child: InteractiveViewer(
                                child: Image.memory(
                                  receipt.bytes,
                                  semanticLabel: receipt.name,
                                  errorBuilder: (_, _, _) =>
                                      const Text('Could not read receipt'),
                                ),
                              ),
                            ),
                          ),
                          child: Image.memory(
                            receipt.bytes,
                            height: 144,
                            semanticLabel: receipt.name,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                const Text('Could not read receipt'),
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed:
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
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit Entry'),
                    ),
                    if (repository.canModifyEntry(
                      entry,
                      AppPermission.deleteEntries,
                    )) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorExpense,
                          side: BorderSide(
                            color: colorExpense.withValues(alpha: 0.5),
                          ),
                        ),
                        onPressed: () => deleteLedgerEntry(
                          context,
                          repository,
                          entry,
                          onDeleted: widget.onDeleted,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 17),
                        label: const Text('Delete Entry'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );

    // Full-screen mode (mobile / TransactionDetailsScreen) — no resize handle
    if (!widget.showHeader) {
      return Container(color: scheme.surface, child: content);
    }

    return SizedBox(
      width: _width,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(left: BorderSide(color: scheme.outlineVariant)),
            ),
            child: content,
          ),
          // Drag handle on left edge
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 6,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (details) {
                setState(() {
                  _width = (_width - details.delta.dx).clamp(
                    _minWidth,
                    _maxWidth,
                  );
                });
              },
              child: MouseRegion(cursor: SystemMouseCursors.resizeLeftRight),
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({
    super.key,
    required this.entry,
    required this.repository,
  });

  final LedgerEntry entry;
  final FinanceRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      appBar: AppBar(
        title: const Text('Transaction Details'),
        actions: [
          IconButton(
            tooltip: 'Edit transaction',
            onPressed:
                repository.canModifyEntry(entry, AppPermission.editEntries)
                ? () => showEntryDialog(context, repository, entry: entry)
                : null,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: DesktopInspector(
          entry: entry,
          repository: repository,
          showHeader: false,
          onDeleted: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

Future<void> deleteLedgerEntry(
  BuildContext context,
  FinanceRepository repository,
  LedgerEntry entry, {
  VoidCallback? onDeleted,
}) async {
  final confirmed =
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete transaction?'),
          content: Text(
            '${entry.description}\n${money(entry.amount)}\n\n'
            'This reverses the account balance and cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xffd93025),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;
  if (!confirmed) return;
  try {
    await repository.deleteEntry(entry.id);
    if (!context.mounted) return;
    onDeleted?.call();
    if (onDeleted == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transaction deleted.')));
    }
  } catch (error) {
    if (context.mounted) showErrorMessage(context, error);
  }
}

class _InspectorHero extends StatelessWidget {
  const _InspectorHero({required this.entry});
  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _entryTypeColor(entry.type);
    final icon = _entryTypeIcon(entry.type);
    final desc = entry.description.trim();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _entryTypeLabel(entry.type).toUpperCase(),
                    style: AppText.caption(
                      color: color,
                    ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.8),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    money(entry.amount),
                    style: AppText.displaySm(
                      color: scheme.onSurface,
                    ).copyWith(fontWeight: FontWeight.w800, color: color),
                  ),
                ],
              ),
            ],
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Text(
              desc,
              style: AppText.bodyLg(
                color: scheme.onSurface,
              ).copyWith(fontWeight: FontWeight.w500),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _InspectorSection extends StatelessWidget {
  const _InspectorSection({required this.children, this.title});

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Text(
                title!,
                style: AppText.titleMd(color: scheme.onSurface),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

class _InspectorRow extends StatelessWidget {
  const _InspectorRow({
    required this.label,
    required this.value,
    this.multiline = false,
    this.emphasized = false,
    this.valueColor,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool multiline;
  final bool emphasized;
  final Color? valueColor;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        crossAxisAlignment: multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppText.bodyMd(
                color: scheme.onSurfaceVariant,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              maxLines: multiline ? 5 : 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppText.bodyMd(color: valueColor ?? scheme.onSurface)
                  .copyWith(
                    fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
                    fontFamily: mono ? 'monospace' : null,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

String _entryTypeLabel(LedgerEntryType type) => switch (type) {
  LedgerEntryType.income => 'Income',
  LedgerEntryType.expense => 'Expense',
  LedgerEntryType.investment => 'Investment',
  LedgerEntryType.refund => 'Refund',
  LedgerEntryType.transfer => 'Transfer',
};

LedgerEntryType? ledgerEntryTypeForName(String name) {
  for (final type in LedgerEntryType.values) {
    if (type.name == name) return type;
  }
  return null;
}

Color _entryTypeColor(LedgerEntryType type) => switch (type) {
  LedgerEntryType.income => const Color(0xff16a34a),
  LedgerEntryType.expense => const Color(0xffdc2626),
  LedgerEntryType.investment => const Color(0xff8b5cf6),
  LedgerEntryType.refund => const Color(0xffd97706),
  LedgerEntryType.transfer => const Color(0xff0175c2),
};

IconData _entryTypeIcon(LedgerEntryType type) => switch (type) {
  LedgerEntryType.income => Icons.south_west_rounded,
  LedgerEntryType.expense => Icons.north_east_rounded,
  LedgerEntryType.investment => Icons.trending_up_rounded,
  LedgerEntryType.refund => Icons.replay_rounded,
  LedgerEntryType.transfer => Icons.swap_horiz_rounded,
};

String _entrySignedAmount(LedgerEntry entry) => switch (entry.type) {
  LedgerEntryType.income => '+${money(entry.amount)}',
  LedgerEntryType.expense => '-${money(entry.amount)}',
  LedgerEntryType.investment => '+${money(entry.amount)}',
  LedgerEntryType.refund => '-${money(entry.amount)}',
  LedgerEntryType.transfer => money(entry.amount),
};

String? _entryStudentId(LedgerEntry entry) =>
    entry.studentId ?? entry.tuitionDetails?.studentId;

String? _entryStudentName(LedgerEntry entry) {
  final name = entry.tuitionDetails?.studentName.trim();
  return name == null || name.isEmpty ? null : name;
}

String? _entryStudentLabel(LedgerEntry entry, FinanceRepository repository) {
  final studentId = _entryStudentId(entry);
  if (studentId == null || studentId.trim().isEmpty) return null;
  final student = repository.studentById(studentId);
  final name = student?.name ?? _entryStudentName(entry);
  if (name == null || name.trim().isEmpty) return studentId;
  return '$name ($studentId)';
}

class _EntryTypePicker extends StatelessWidget {
  const _EntryTypePicker({
    required this.selected,
    required this.onSelected,
    this.includeTransfer = true,
  });

  final LedgerEntryType selected;
  final ValueChanged<LedgerEntryType> onSelected;
  final bool includeTransfer;

  @override
  Widget build(BuildContext context) {
    final types = [
      LedgerEntryType.income,
      LedgerEntryType.expense,
      LedgerEntryType.investment,
      LedgerEntryType.refund,
      if (includeTransfer) LedgerEntryType.transfer,
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final type in types)
          _EntryTypeChip(
            type: type,
            selected: selected == type,
            onTap: () => onSelected(type),
          ),
      ],
    );
  }
}

class _EntryTypeChip extends StatelessWidget {
  const _EntryTypeChip({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final LedgerEntryType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _entryTypeColor(type);
    final icon = _entryTypeIcon(type);
    final label = _entryTypeLabel(type);
    return ScaleOnPress(
      scale: 0.95,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 38,
            constraints: const BoxConstraints(minWidth: 110),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? color : color.withValues(alpha: 0.08),
              border: Border.all(
                color: selected ? color : color.withValues(alpha: 0.30),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: selected ? Colors.white : color),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: AppText.bodyMd(
                    color: selected ? Colors.white : color,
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
