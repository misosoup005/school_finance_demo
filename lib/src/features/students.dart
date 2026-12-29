part of 'home_shell.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({
    super.key,
    required this.repository,
    required this.selectedStudentId,
    required this.hasInspector,
    required this.onStudentSelected,
    this.initialStatusFilter = 'all',
  });

  final FinanceRepository repository;
  final String? selectedStudentId;
  final bool hasInspector;
  final ValueChanged<Student> onStudentSelected;
  final String initialStatusFilter;

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  final _searchController = TextEditingController();
  String? _selectedGrade;
  late String _selectedStatus = widget.initialStatusFilter;

  @override
  void didUpdateWidget(StudentsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialStatusFilter != widget.initialStatusFilter) {
      _selectedStatus = widget.initialStatusFilter;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final query = _searchController.text.trim().toLowerCase();
    final overdueIds = {
      ...widget.repository.overdueStudents.map((s) => s.id),
      ...widget.repository.studentsWithDueDatePassed.map((s) => s.id),
    };
    final dueSoonIds = {
      ...widget.repository.studentsDueToday.map((s) => s.id),
      ...widget.repository.studentsDueSoon.map((s) => s.id),
    };
    final grades =
        widget.repository.students.map((s) => s.grade).toSet().toList()
          ..sort(_compareSchoolClasses);
    final students = widget.repository.students.where((s) {
      final matchesSearch =
          query.isEmpty ||
          s.id.toLowerCase().contains(query) ||
          s.name.toLowerCase().contains(query);
      final matchesGrade = _selectedGrade == null || s.grade == _selectedGrade;
      final matchesStatus = switch (_selectedStatus) {
        'overdue' => overdueIds.contains(s.id),
        'dueSoon' => dueSoonIds.contains(s.id),
        _ => true,
      };
      return matchesSearch && matchesGrade && matchesStatus;
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: AppText.bodyMd(color: scheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search by name or ID…',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: widget.repository.can(AppPermission.manageStudents)
                    ? () => showStudentDialog(context, widget.repository)
                    : null,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                label: const Text('Add Student'),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              _FilterPill(
                label: 'Class',
                icon: Icons.class_outlined,
                value: _selectedGrade ?? 'all',
                options: {'all': 'All Classes', for (final g in grades) g: g},
                onChanged: (v) =>
                    setState(() => _selectedGrade = v == 'all' ? null : v),
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label: 'Status',
                icon: Icons.payment_outlined,
                value: _selectedStatus,
                options: const {
                  'all': 'All',
                  'overdue': 'Overdue',
                  'dueSoon': 'Due soon',
                },
                onChanged: (v) => setState(() => _selectedStatus = v),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: scheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: students.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people_outline_rounded,
                            size: 40,
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            query.isNotEmpty ||
                                    _selectedGrade != null ||
                                    _selectedStatus != 'all'
                                ? 'No students match your filter.'
                                : 'No students added yet.',
                            style: AppText.bodyMd(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.sizeOf(context).width < 900 ? 90 : 0,
                      ),
                      itemCount: students.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        indent: 72,
                        color: scheme.outlineVariant,
                      ),
                      itemBuilder: (context, index) {
                        final student = students[index];
                        final selected = student.id == widget.selectedStudentId;
                        return _StudentRow(
                          student: student,
                          repository: widget.repository,
                          selected: selected,
                          onTap: () {
                            widget.onStudentSelected(student);
                            if (!widget.hasInspector) {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => StudentDetailsScreen(
                                    student: student,
                                    repository: widget.repository,
                                  ),
                                ),
                              );
                            }
                          },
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

class _StudentRow extends StatefulWidget {
  const _StudentRow({
    required this.student,
    required this.repository,
    required this.selected,
    required this.onTap,
  });

  final Student student;
  final FinanceRepository repository;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_StudentRow> createState() => _StudentRowState();
}

class _StudentRowState extends State<_StudentRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    final repository = widget.repository;
    final scheme = Theme.of(context).colorScheme;
    final due = repository.tuitionDueForStudent(student.id);
    final paid = repository.tuitionPaidForStudent(student.id);
    final nextDue = repository.nextFeeDueDateForStudent(student.id);

    final String statusLine;
    final Color statusColor;
    if (due <= 0) {
      statusLine = 'Tuition paid';
      statusColor = colorIncome;
    } else if (paid == 0) {
      statusLine = 'Tuition unpaid';
      statusColor = scheme.onSurfaceVariant;
    } else {
      statusLine = '${money(due)} remaining';
      statusColor = colorExpense;
    }

    final nextDueStr = nextDue != null ? 'Due ${shortDate(nextDue)}' : '';

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: ScaleOnPress(
        scale: 0.98,
        child: Material(
          color: widget.selected
              ? scheme.primary.withValues(alpha: 0.08)
              : Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: SizedBox(
              height: 88,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // Icon box
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _isHovered
                            ? scheme.primary.withValues(alpha: 0.18)
                            : scheme.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Center(
                        child: Text(
                          student.name.isEmpty
                              ? '?'
                              : student.name[0].toUpperCase(),
                          style: AppText.titleLg(color: scheme.primary)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Main content
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.titleLg(color: scheme.onSurface)
                                .copyWith(
                                  fontWeight: widget.selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${student.id} · ${student.grade}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyMd(
                              color: scheme.onSurfaceVariant,
                            ).copyWith(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              text: statusLine,
                              children: [
                                if (nextDueStr.isNotEmpty)
                                  TextSpan(
                                    text: ' · $nextDueStr',
                                    style: AppText.bodySm(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodySm(color: statusColor)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Right: fee amount due
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            money(paid),
                            textAlign: TextAlign.right,
                            style: AppText.titleLg(color: colorIncome)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (student.discountPercent > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${student.discountPercent.toStringAsFixed(0)}% discount',
                              textAlign: TextAlign.right,
                              style: AppText.bodySm(
                                color: scheme.onSurfaceVariant.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ],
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

int _compareSchoolClasses(String left, String right) {
  final leftRank = _schoolClassRank(left);
  final rightRank = _schoolClassRank(right);
  final rankComparison = leftRank.compareTo(rightRank);
  if (rankComparison != 0) return rankComparison;
  return left.toLowerCase().compareTo(right.toLowerCase());
}

int _schoolClassRank(String value) {
  var normalized = value.trim().toLowerCase().replaceAll(
    RegExp(r'[\s_-]+'),
    '',
  );
  if (normalized == 'alevel' || normalized == 'alevels') return 300;

  normalized = normalized
      .replaceFirst(RegExp(r'^year'), 'y')
      .replaceFirst(RegExp(r'^grade'), 'y')
      .replaceFirst(RegExp(r'^secondary'), 's')
      .replaceFirst(RegExp(r'^sec'), 's');

  final yearMatch = RegExp(r'^y([1-7])$').firstMatch(normalized);
  if (yearMatch != null) return 100 + int.parse(yearMatch.group(1)!);

  final secondaryMatch = RegExp(r'^s([1-4])([ab]?)$').firstMatch(normalized);
  if (secondaryMatch != null) {
    final level = int.parse(secondaryMatch.group(1)!);
    final section = switch (secondaryMatch.group(2)) {
      'a' => 1,
      'b' => 2,
      _ => 0,
    };
    return 200 + (level * 10) + section;
  }

  return 1000;
}

class StudentInspector extends StatefulWidget {
  const StudentInspector({
    super.key,
    required this.student,
    required this.repository,
    this.showHeader = true,
    this.onClosed,
  });

  final Student? student;
  final FinanceRepository repository;
  final bool showHeader;
  final VoidCallback? onClosed;

  @override
  State<StudentInspector> createState() => _StudentInspectorState();
}

class _StudentInspectorState extends State<StudentInspector> {
  double _width = 420;
  static const _minWidth = 320.0;
  static const _maxWidth = 680.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = widget.student;
    final repository = widget.repository;
    if (current == null) {
      return SizedBox(
        width: _width,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              left: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_search_rounded,
                    size: 36,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Select a student\nto view their details.',
                    textAlign: TextAlign.center,
                    style: AppText.bodyMd(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final payments = repository.paymentsForStudent(current.id);
    final categories =
        repository.feeCategoriesForStudent(current.id).entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final totalPaid = payments.fold<double>(
      0,
      (sum, payment) => sum + payment.amount,
    );
    final paidMonths =
        payments
            .expand(
              (payment) => payment.tuitionDetails?.paidMonths ?? const <int>[],
            )
            .toSet()
            .toList()
          ..sort();
    final annualTuition = current.scheduledTuitionDue;
    final hostelPaid = repository.hostelPaidForStudent(current.id);
    final hostelProgress =
        !current.isHostelResident || current.scheduledHostelDue == 0
        ? 0.0
        : (hostelPaid / current.scheduledHostelDue).clamp(0.0, 1.0);
    final tuitionProgress = annualTuition == 0
        ? 0.0
        : (repository.tuitionPaidForStudent(current.id) / annualTuition).clamp(
            0.0,
            1.0,
          );

    final scheme = theme.colorScheme;

    Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader)
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Student Details',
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
              _StudentIdentityCard(student: current),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tuition',
                            style: AppText.bodySm(
                              color: theme.colorScheme.onSurface,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '${(tuitionProgress * 100).toStringAsFixed(0)}% paid'
                          '${current.discountPercent > 0 ? ' - ${current.discountPercent.toStringAsFixed(0)}% discount' : ''}',
                          style: AppText.bodySm(
                            color: theme.colorScheme.primary,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      value: tuitionProgress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${money(repository.tuitionPaidForStudent(current.id))} of ${money(annualTuition)}',
                      style: AppText.caption(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (current.isHostelResident) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Hostel Fee Progress',
                              style: AppText.bodySm(
                                color: theme.colorScheme.onSurface,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            '${(hostelProgress * 100).toStringAsFixed(0)}% paid',
                            style: AppText.bodySm(color: colorIncome)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      LinearProgressIndicator(
                        value: hostelProgress,
                        minHeight: 8,
                        color: const Color(0xff30b868),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${money(hostelPaid)} of ${money(current.scheduledHostelDue)}',
                        style: AppText.caption(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              _InspectorSection(
                title: 'Fee Summary',
                children: [
                  _InspectorRow(
                    label: 'Total Paid',
                    value: money(totalPaid),
                    emphasized: true,
                  ),
                  _InspectorRow(
                    label: 'Tuition Due',
                    value: money(repository.tuitionDueForStudent(current.id)),
                    emphasized: true,
                  ),
                  if (current.isHostelResident)
                    _InspectorRow(
                      label: 'Hostel Due',
                      value: money(repository.hostelDueForStudent(current.id)),
                      emphasized: true,
                    ),
                  _InspectorRow(
                    label: 'Tuition Months',
                    value: paidMonths.isEmpty
                        ? 'None'
                        : paidMonthsLabel(paidMonths),
                    multiline: true,
                  ),
                  _InspectorRow(
                    label: 'Next Tuition',
                    value:
                        repository.nextFeeDueDateForStudent(current.id) == null
                        ? 'Not scheduled'
                        : shortDate(
                            repository.nextFeeDueDateForStudent(current.id)!,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _InspectorSection(
                title: 'Fee Categories Paid',
                children: categories.isEmpty
                    ? const [_InspectorRow(label: 'Payments', value: 'None')]
                    : [
                        for (final category in categories)
                          _InspectorRow(
                            label: category.key,
                            value: money(category.value),
                          ),
                      ],
              ),
              const SizedBox(height: 10),
              _InspectorSection(
                title: 'Payment History',
                children: payments.isEmpty
                    ? const [
                        _InspectorRow(label: 'Transactions', value: 'None'),
                      ]
                    : [
                        for (final payment in payments)
                          _InspectorRow(
                            label: shortDate(payment.createdAt),
                            value:
                                '${payment.category} - ${money(payment.amount)}',
                            multiline: true,
                          ),
                      ],
              ),

              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: repository.can(AppPermission.manageStudents)
                    ? () => showStudentDialog(
                        context,
                        repository,
                        student: current,
                      )
                    : null,
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit Student'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorExpense,
                  side: BorderSide(color: colorExpense.withValues(alpha: 0.5)),
                ),
                onPressed: repository.can(AppPermission.manageStudents)
                    ? () => _deleteStudent(context, repository, current)
                    : null,
                icon: const Icon(Icons.delete_outline, size: 17),
                label: const Text('Delete Student'),
              ),
            ],
          ),
        ),
      ],
    );

    if (!widget.showHeader) {
      return Container(color: scheme.surface, child: body);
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
            child: body,
          ),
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

  Future<void> _deleteStudent(
    BuildContext context,
    FinanceRepository repository,
    Student student,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete student?'),
            content: Text(
              '${student.name} (${student.id})\n\n'
              'This will permanently remove the student record. This cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: colorExpense),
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
      await repository.deleteStudent(student.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Student deleted.')));
      }
    } catch (error) {
      if (context.mounted) showErrorMessage(context, error);
    }
  }
}

class _StudentIdentityCard extends StatelessWidget {
  const _StudentIdentityCard({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = student.name.isEmpty ? '?' : student.name[0].toUpperCase();
    String formatFeeMonth(int? v) {
      if (v == null) return '?';
      final d = feeMonthDate(v, fallbackYear: DateTime.now().year);
      return '${monthNames[d.month - 1].substring(0, 3)} ${d.year}';
    }

    final feePeriod =
        '${formatFeeMonth(student.feeStartMonth)} – ${formatFeeMonth(student.feeEndMonth)}'
        ' (${student.scheduledFeeMonths} months)';

    return Container(
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: AppText.displaySm(color: scheme.primary)
                          .copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: AppText.titleLg(color: scheme.onSurface)
                            .copyWith(fontWeight: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _IdentityTag(
                            label: student.id,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          _IdentityTag(
                            label: student.grade,
                            color: scheme.secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: scheme.primary.withValues(alpha: 0.15)),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              children: [
                _IdentityRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Academic Year',
                  value: student.academicYear,
                  scheme: scheme,
                ),
                _IdentityRow(
                  icon: Icons.date_range_outlined,
                  label: 'Fee Period',
                  value: feePeriod,
                  scheme: scheme,
                ),
                _IdentityRow(
                  icon: Icons.payments_outlined,
                  label: 'Monthly School Fee',
                  value: money(student.grossMonthlyTuition),
                  scheme: scheme,
                ),
                if (student.discountPercent > 0)
                  _IdentityRow(
                    icon: Icons.discount_outlined,
                    label: 'Discount',
                    value:
                        '${student.discountPercent.toStringAsFixed(0)}% fee reduction',
                    valueColor: colorIncome,
                    scheme: scheme,
                  ),
                if (student.phone.isNotEmpty)
                  _IdentityRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: student.phone,
                    scheme: scheme,
                  ),
                if (student.dateOfBirth != null)
                  _IdentityRow(
                    icon: Icons.cake_outlined,
                    label: 'Date of Birth',
                    value: shortDate(student.dateOfBirth!),
                    scheme: scheme,
                  ),
                if (student.address.isNotEmpty)
                  _IdentityRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: student.address,
                    multiline: true,
                    scheme: scheme,
                  ),
                if (student.remark.isNotEmpty)
                  _IdentityRow(
                    icon: Icons.notes_outlined,
                    label: 'Remark',
                    value: student.remark,
                    multiline: true,
                    italic: true,
                    scheme: scheme,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IdentityTag extends StatelessWidget {
  const _IdentityTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: AppText.bodySm(color: color)
            .copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.scheme,
    this.valueColor,
    this.multiline = false,
    this.italic = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final ColorScheme scheme;
  final Color? valueColor;
  final bool multiline;
  final bool italic;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 16,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: AppText.bodyMd(color: scheme.onSurfaceVariant)
                  .copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: multiline ? 3 : 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodyMd(color: valueColor ?? scheme.onSurface)
                  .copyWith(
                    fontWeight: FontWeight.w600,
                    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class StudentDetailsScreen extends StatelessWidget {
  const StudentDetailsScreen({
    super.key,
    required this.student,
    required this.repository,
  });

  final Student student;
  final FinanceRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      appBar: AppBar(title: const Text('Student Details')),
      body: SafeArea(
        child: StudentInspector(
          student: student,
          repository: repository,
          showHeader: false,
        ),
      ),
    );
  }
}
