part of 'home_shell.dart';

Future<void> showEntryDialog(
  BuildContext context,
  FinanceRepository repository, {
  LedgerEntry? entry,
}) {
  if (repository.accounts.isEmpty) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No accounts available'),
        content: const Text(
          'Add at least one active account in Setup before recording an entry.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  return showDialog(
    context: context,
    builder: (_) => EntryDialog(repository: repository, entry: entry),
  );
}

class EntryDialog extends StatefulWidget {
  const EntryDialog({super.key, required this.repository, this.entry});

  final FinanceRepository repository;
  final LedgerEntry? entry;

  @override
  State<EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<EntryDialog> {
  LedgerEntryType type = LedgerEntryType.income;
  String? accountId;
  String? targetAccountId;
  String? selectedStudentId;
  PaymentFrequency paymentFrequency = PaymentFrequency.oneTime;

  String? studentValidationError;
  final receipts = <Receipt>[];
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  final studentNameController = TextEditingController();
  final studentIdController = TextEditingController();
  final tuitionPerMonthController = TextEditingController();
  final Set<int> selectedPaidMonths = {};
  late DateTime entryDate;
  bool _applyingStudentAutocomplete = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    type = entry?.type ?? LedgerEntryType.income;
    accountId = entry?.accountId ?? widget.repository.accounts.first.id;
    targetAccountId =
        entry?.targetAccountId ??
        (widget.repository.accounts.length > 1
            ? widget.repository.accounts[1].id
            : null);
    categoryController.text = entry?.category ?? '';
    descriptionController.text = entry?.description ?? '';
    amountController.text = entry?.amount.toStringAsFixed(0) ?? '';
    selectedStudentId = entry?.studentId ?? entry?.tuitionDetails?.studentId;
    final linkedStudent = selectedStudentId == null
        ? null
        : widget.repository.studentById(selectedStudentId!);
    studentNameController.text =
        entry?.tuitionDetails?.studentName ?? linkedStudent?.name ?? '';
    studentIdController.text =
        entry?.tuitionDetails?.studentId ?? linkedStudent?.id ?? '';
    entryDate = entry?.createdAt ?? DateTime.now();
    tuitionPerMonthController.text = entry?.tuitionDetails != null
        ? entry!.tuitionDetails!.tuitionPerMonth.toStringAsFixed(0)
        : entry?.monthlyAmount != null
        ? entry!.monthlyAmount!.toStringAsFixed(0)
        : entry?.paymentFrequency == PaymentFrequency.recurring &&
              (entry?.recurringMonths.isNotEmpty ?? false)
        ? (entry!.amount / entry.recurringMonths.length).toStringAsFixed(0)
        : '';
    paymentFrequency = entry?.paymentFrequency ?? PaymentFrequency.oneTime;
    receipts.addAll(entry?.receipts ?? const []);
    if (entry?.tuitionDetails != null) {
      selectedPaidMonths.addAll(
        entry!.tuitionDetails!.paidMonths.map(
          (value) =>
              feeMonthKey(feeMonthDate(value, fallbackYear: entryDate.year)),
        ),
      );
    } else {
      selectedPaidMonths.addAll(entry?.recurringMonths ?? const []);
    }
    _ensureValidCategory();
  }

  @override
  void dispose() {
    categoryController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    studentNameController.dispose();
    studentIdController.dispose();
    tuitionPerMonthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.entry == null ? 'New Ledger Entry' : 'Edit ${widget.entry!.id}',
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DialogSection(
                title: 'Transaction Schedule',
                children: [
                  _EntryTypePicker(
                    selected: type,
                    includeTransfer: widget.repository.canPostEntryType(
                      LedgerEntryType.transfer,
                    ),
                    onSelected: (value) => setState(() {
                      type = value;
                      if (type == LedgerEntryType.transfer) {
                        categoryController.text = 'Transfer';
                        studentIdController.clear();
                        studentNameController.clear();
                        selectedStudentId = null;
                        paymentFrequency = PaymentFrequency.oneTime;
                        selectedPaidMonths.clear();
                      }
                      _ensureValidCategory();
                    }),
                  ),
                  if (type != LedgerEntryType.transfer) ...[
                    const SizedBox(height: 12),
                    Builder(
                      builder: (context) {
                        final scheme = Theme.of(context).colorScheme;
                        Widget chip(
                          PaymentFrequency freq,
                          IconData icon,
                          String label,
                        ) {
                          final sel = paymentFrequency == freq;
                          return Expanded(
                            child: ScaleOnPress(
                              scale: 0.95,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => setState(() {
                                    paymentFrequency = freq;
                                    if (!tuitionMode &&
                                        paymentFrequency ==
                                            PaymentFrequency.oneTime) {
                                      selectedPaidMonths.clear();
                                    }
                                  }),
                                  borderRadius: BorderRadius.circular(8),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: sel
                                          ? scheme.primary
                                          : scheme.surfaceContainerLow,
                                      border: Border.all(
                                        color: sel
                                            ? scheme.primary
                                            : scheme.outlineVariant,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          icon,
                                          size: 15,
                                          color: sel
                                              ? scheme.onPrimary
                                              : scheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          label,
                                          style:
                                              AppText.bodyMd(
                                                color: sel
                                                    ? scheme.onPrimary
                                                    : scheme.onSurface,
                                              ).copyWith(
                                                fontWeight: FontWeight.w600,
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

                        return Row(
                          children: [
                            chip(
                              PaymentFrequency.oneTime,
                              Icons.looks_one_outlined,
                              'One Time',
                            ),
                            const SizedBox(width: 8),
                            chip(
                              PaymentFrequency.recurring,
                              Icons.repeat_rounded,
                              'Recurring',
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _selectEntryDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Entry date',
                        prefixIcon: const Icon(
                          Icons.calendar_month_outlined,
                          size: 18,
                        ),
                        suffixIcon: Icon(
                          Icons.expand_more_rounded,
                          size: 18,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      child: Text(
                        shortDate(entryDate),
                        style: AppText.bodyMd(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              _DialogSection(
                title: 'Transaction Details',
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: accountId,
                    icon: const Icon(Icons.expand_more_rounded, size: 18),
                    borderRadius: BorderRadius.circular(10),
                    dropdownColor: Theme.of(context).colorScheme.surface,
                    decoration: InputDecoration(
                      labelText: type == LedgerEntryType.transfer
                          ? 'From account'
                          : 'Account',
                      prefixIcon: const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 18,
                      ),
                    ),
                    items: [
                      for (final account in widget.repository.accounts)
                        DropdownMenuItem(
                          value: account.id,
                          child: Row(
                            children: [
                              Icon(financeIcon(account.iconKey), size: 18),
                              const SizedBox(width: 8),
                              Text(account.name),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => accountId = value),
                  ),
                  if (type == LedgerEntryType.transfer) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: targetAccountId,
                      icon: const Icon(Icons.expand_more_rounded, size: 18),
                      borderRadius: BorderRadius.circular(10),
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      decoration: const InputDecoration(
                        labelText: 'To account',
                        prefixIcon: Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 18,
                        ),
                      ),
                      items: [
                        for (final account in widget.repository.accounts)
                          DropdownMenuItem(
                            value: account.id,
                            child: Row(
                              children: [
                                Icon(financeIcon(account.iconKey), size: 18),
                                const SizedBox(width: 8),
                                Text(account.name),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => targetAccountId = value),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (type == LedgerEntryType.transfer)
                    TextField(
                      controller: categoryController,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined, size: 18),
                      ),
                    )
                  else
                    DropdownButtonFormField<String>(
                      key: ValueKey('entry-category-${type.name}'),
                      initialValue: _selectedCategory,
                      isExpanded: true,
                      menuMaxHeight: 360,
                      icon: const Icon(Icons.expand_more_rounded, size: 18),
                      borderRadius: BorderRadius.circular(10),
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        prefixIcon: const Icon(
                          Icons.category_outlined,
                          size: 18,
                        ),
                        helperText: _availableCategories.isEmpty
                            ? 'Add a ${type.name} category in Setup first'
                            : null,
                      ),
                      items: [
                        for (final category in _availableCategories)
                          DropdownMenuItem(
                            value: category.name,
                            child: Row(
                              children: [
                                Icon(financeIcon(category.iconKey), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    category.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      onChanged: _availableCategories.isEmpty
                          ? null
                          : (value) => setState(() {
                              categoryController.text = value ?? '';
                              studentValidationError = null;
                              if (tuitionMode) {
                                paymentFrequency = PaymentFrequency.oneTime;
                                selectedPaidMonths.clear();
                                final student = _matchingTuitionStudent();
                                if (student != null) _fillStudent(student);
                              } else if (paymentFrequency ==
                                  PaymentFrequency.oneTime) {
                                selectedPaidMonths.clear();
                              }
                            }),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.description_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount paid',
                      prefixIcon: Icon(Icons.payments_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ScaleOnPress(
                    child: OutlinedButton.icon(
                      onPressed: _pickVoucher,
                      icon: const Icon(Icons.attach_file, size: 16),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      label: Text(
                        receipts.isEmpty
                            ? 'Attach sample receipt images'
                            : 'Add receipt images (${receipts.length})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (receipts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Column(
                      children: [
                        for (var i = 0; i < receipts.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.image_outlined, size: 17),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      receipts[i].name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.bodySm(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove receipt',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () =>
                                        setState(() => receipts.removeAt(i)),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 17,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
              if (type != LedgerEntryType.transfer)
                _DialogSection(
                  title: 'Student Association',
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: studentIdController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              labelText: tuitionMode
                                  ? 'Student ID'
                                  : 'Student ID (optional)',
                              prefixIcon: const Icon(
                                Icons.badge_outlined,
                                size: 18,
                              ),
                              errorText: studentValidationError,
                            ),
                            onChanged: _studentIdChanged,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: studentNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: tuitionMode
                                  ? 'Student Name'
                                  : 'Student Name (optional)',
                              prefixIcon: const Icon(
                                Icons.person_outline,
                                size: 18,
                              ),
                            ),
                            onChanged: _studentNameChanged,
                          ),
                        ),
                      ],
                    ),
                    if (_matchingTuitionStudent()?.attendanceType ==
                        StudentAttendanceType.partTime) ...[
                      const SizedBox(height: 10),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Part-time student: enter the full amount received. '
                          'The system will recognize 40% as revenue.',
                        ),
                      ),
                    ],
                    if (tuitionMode ||
                        (paymentFrequency == PaymentFrequency.recurring)) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: tuitionPerMonthController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: _tuitionAmountLabel,
                          prefixIcon: const Icon(
                            Icons.money_outlined,
                            size: 18,
                          ),
                        ),
                        onChanged: (_) => _updateTuitionDescription(),
                      ),
                    ],
                    if (!tuitionMode &&
                        paymentFrequency == PaymentFrequency.recurring) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _selectRecurringMonths,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Recurring months being paid for',
                            prefixIcon: Icon(
                              Icons.date_range_outlined,
                              size: 18,
                            ),
                            suffixIcon: Icon(Icons.arrow_drop_down),
                          ),
                          child: Text(
                            selectedPaidMonths.isEmpty
                                ? 'Select months'
                                : paidMonthsLabel(selectedPaidMonths.toList()),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyMd(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (tuitionMode) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _selectRecurringMonths,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Months being paid for',
                            prefixIcon: Icon(
                              Icons.date_range_outlined,
                              size: 18,
                            ),
                            suffixIcon: Icon(Icons.arrow_drop_down),
                          ),
                          child: Text(
                            selectedPaidMonths.isEmpty
                                ? 'Select months'
                                : paidMonthsLabel(selectedPaidMonths.toList()),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyMd(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            final hasStudentInput =
                studentIdController.text.trim().isNotEmpty ||
                studentNameController.text.trim().isNotEmpty;
            final shouldValidateStudent = tuitionMode || hasStudentInput;
            final matchedStudent = shouldValidateStudent
                ? _matchingTuitionStudent()
                : null;
            if (shouldValidateStudent && matchedStudent == null) {
              setState(() {
                studentValidationError =
                    'Student ID and name must match an existing student';
              });
              return;
            }
            if (tuitionMode &&
                studentFeeType == StudentFeeType.hostel &&
                matchedStudent?.isHostelResident != true) {
              setState(() {
                studentValidationError =
                    'This student is not registered for the school hostel';
              });
              return;
            }
            final amount = double.tryParse(
              amountController.text.trim().replaceAll(',', ''),
            );
            final category = categoryController.text.trim();
            final description = descriptionController.text.trim();
            final tuitionPerMonth = double.tryParse(
              tuitionPerMonthController.text.trim(),
            );
            final tuitionDetails =
                tuitionMode &&
                    tuitionPerMonth != null &&
                    selectedPaidMonths.isNotEmpty
                ? TuitionDetails(
                    studentName: matchedStudent!.name,
                    studentId: matchedStudent.id,
                    tuitionPerMonth: tuitionPerMonth,
                    paidMonths: (selectedPaidMonths.toList()..sort()),
                    installmentType: TuitionInstallmentType.monthly,
                    discountPercent: 0,
                    feeType: studentFeeType,
                  )
                : null;
            final invalidTransfer =
                type == LedgerEntryType.transfer &&
                (targetAccountId == null || targetAccountId == accountId);
            final invalidRecurring =
                type != LedgerEntryType.transfer &&
                !tuitionMode &&
                paymentFrequency == PaymentFrequency.recurring &&
                selectedPaidMonths.isEmpty;
            final invalidRecurringMonthlyAmount =
                type != LedgerEntryType.transfer &&
                !tuitionMode &&
                paymentFrequency == PaymentFrequency.recurring &&
                (tuitionPerMonth == null || tuitionPerMonth <= 0);
            if (amount == null ||
                !amount.isFinite ||
                amount <= 0 ||
                accountId == null ||
                category.isEmpty ||
                description.isEmpty ||
                (tuitionMode &&
                    (tuitionDetails == null ||
                        tuitionDetails.studentName.isEmpty ||
                        tuitionDetails.studentId.isEmpty ||
                        tuitionDetails.tuitionPerMonth <= 0)) ||
                invalidTransfer ||
                invalidRecurring ||
                invalidRecurringMonthlyAmount) {
              showErrorMessage(
                context,
                invalidTransfer ? 'Choose two different accounts.' : 'Check the category, description, amount and payment months.',
              );
              return;
            }
            try {
              final savedVoucherName = receipts.isEmpty
                  ? (widget.entry?.receipts.isEmpty == true
                        ? widget.entry!.voucherName
                        : '')
                  : receipts.map((image) => image.name).join(', ');
              if (widget.entry == null) {
                await widget.repository.addEntry(
                  type: type,
                  accountId: accountId!,
                  targetAccountId: type == LedgerEntryType.transfer
                      ? targetAccountId
                      : null,
                  category: category,
                  description: description,
                  amount: amount,
                  studentId: type == LedgerEntryType.transfer
                      ? null
                      : matchedStudent?.id,
                  paymentFrequency: paymentFrequency,
                  recurringMonths:
                      !tuitionMode &&
                          paymentFrequency == PaymentFrequency.recurring
                      ? (selectedPaidMonths.toList()..sort())
                      : const [],
                  monthlyAmount:
                      !tuitionMode &&
                          paymentFrequency == PaymentFrequency.recurring
                      ? tuitionPerMonth
                      : null,
                  dueDate: null,
                  voucherName: savedVoucherName,
                  receipts: receipts,
                  tuitionDetails: tuitionDetails,
                  transactionDate: entryDate,
                );
              } else {
                await widget.repository.updateEntry(
                  entryId: widget.entry!.id,
                  type: type,
                  accountId: accountId!,
                  targetAccountId: type == LedgerEntryType.transfer
                      ? targetAccountId
                      : null,
                  category: category,
                  description: description,
                  amount: amount,
                  studentId: type == LedgerEntryType.transfer
                      ? null
                      : matchedStudent?.id,
                  paymentFrequency: paymentFrequency,
                  recurringMonths:
                      !tuitionMode &&
                          paymentFrequency == PaymentFrequency.recurring
                      ? (selectedPaidMonths.toList()..sort())
                      : const [],
                  monthlyAmount:
                      !tuitionMode &&
                          paymentFrequency == PaymentFrequency.recurring
                      ? tuitionPerMonth
                      : null,
                  dueDate: null,
                  voucherName: savedVoucherName,
                  receipts: receipts,
                  tuitionDetails: tuitionDetails,
                  transactionDate: entryDate,
                );
              }
              if (context.mounted) Navigator.pop(context);
            } catch (error) {
              if (context.mounted) showErrorMessage(context, error);
            }
          },
          child: Text(widget.entry == null ? 'Record' : 'Save Changes'),
        ),
      ],
    );
  }

  Student? _matchingTuitionStudent() {
    final id = studentIdController.text.trim().toLowerCase();
    final name = studentNameController.text.trim().toLowerCase();
    if (id.isEmpty || name.isEmpty) return null;
    for (final student in widget.repository.students) {
      if (student.id.toLowerCase() == id &&
          student.name.toLowerCase() == name) {
        return student;
      }
    }
    return null;
  }

  void _autocompleteStudentField({
    required TextEditingController controller,
    required String typedValue,
    required String Function(Student student) targetText,
    required bool Function(Student student, String query) exactMatch,
    required bool Function(Student student, String query) prefixMatch,
    required void Function(Student student) fillOtherFields,
  }) {
    if (_applyingStudentAutocomplete) return;
    final query = typedValue.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() {
        studentValidationError = null;
        selectedStudentId = null;
      });
      return;
    }

    final exact = widget.repository.students
        .where((student) => exactMatch(student, query))
        .toList(growable: false);
    if (exact.length == 1) {
      setState(() {
        studentValidationError = null;
        fillOtherFields(exact.single);
      });
      return;
    }

    final prefix = widget.repository.students
        .where((student) => prefixMatch(student, query))
        .toList(growable: false);
    if (query.length < 2 || prefix.length != 1) {
      setState(() {
        studentValidationError = null;
        selectedStudentId = null;
      });
      return;
    }

    final student = prefix.single;
    final completedText = targetText(student);
    if (completedText.length <= typedValue.length) return;

    _applyingStudentAutocomplete = true;
    controller.value = TextEditingValue(
      text: completedText,
      selection: TextSelection(
        baseOffset: typedValue.length,
        extentOffset: completedText.length,
      ),
    );
    _applyingStudentAutocomplete = false;
    setState(() {
      studentValidationError = null;
      fillOtherFields(student);
    });
  }

  List<FinanceCategory> get _availableCategories =>
      widget.repository.categoriesForCurrentUser(type: type);

  FinanceCategory? get _selectedFinanceCategory {
    final current = categoryController.text.trim();
    for (final category in _availableCategories) {
      if (category.name == current) return category;
    }
    return null;
  }

  StudentFeeType? _feeTypeForCategory(FinanceCategory category) {
    final id = category.id.trim().toLowerCase();
    final name = category.name.trim().toLowerCase();
    if (id == 'tuition' || name == 'tuition' || name == 'tuition fees') {
      return StudentFeeType.tuition;
    }
    if (id == 'hostel' || name == 'hostel' || name == 'hostel fees') {
      return StudentFeeType.hostel;
    }
    return null;
  }

  StudentFeeType? get _selectedStudentFeeType =>
      type == LedgerEntryType.income && _selectedFinanceCategory != null
      ? _feeTypeForCategory(_selectedFinanceCategory!)
      : null;

  bool get tuitionMode => _selectedStudentFeeType != null;

  StudentFeeType get studentFeeType =>
      _selectedStudentFeeType ?? StudentFeeType.tuition;

  String get _tuitionAmountLabel {
    if (!tuitionMode) return 'Monthly recurring amount';
    final feeLabel = studentFeeType == StudentFeeType.hostel
        ? 'hostel fee'
        : 'tuition';
    return 'Monthly $feeLabel amount';
  }

  String? get _selectedCategory {
    final current = categoryController.text.trim();
    return _availableCategories.any((category) => category.name == current)
        ? current
        : null;
  }

  void _ensureValidCategory() {
    if (type == LedgerEntryType.transfer) return;
    final categories = _availableCategories;
    if (categories.isEmpty) {
      categoryController.clear();
      return;
    }
    if (!categories.any(
      (category) => category.name == categoryController.text,
    )) {
      FinanceCategory? generalCategory;
      for (final category in categories) {
        if (_feeTypeForCategory(category) == null) {
          generalCategory = category;
          break;
        }
      }
      categoryController.text = (generalCategory ?? categories.first).name;
    }
  }

  void _studentIdChanged(String value) {
    _autocompleteStudentField(
      controller: studentIdController,
      typedValue: value,
      targetText: (student) => student.id,
      exactMatch: (student, query) => student.id.toLowerCase() == query,
      prefixMatch: (student, query) =>
          student.id.toLowerCase().startsWith(query),
      fillOtherFields: (student) => _fillStudent(
        student,
        updateId: student.id.toLowerCase() == value.trim().toLowerCase(),
      ),
    );
  }

  void _studentNameChanged(String value) {
    _autocompleteStudentField(
      controller: studentNameController,
      typedValue: value,
      targetText: (student) => student.name,
      exactMatch: (student, query) => student.name.toLowerCase() == query,
      prefixMatch: (student, query) =>
          student.name.toLowerCase().startsWith(query),
      fillOtherFields: (student) => _fillStudent(
        student,
        updateName: student.name.toLowerCase() == value.trim().toLowerCase(),
      ),
    );
  }

  void _fillStudent(
    Student student, {
    bool updateId = true,
    bool updateName = true,
  }) {
    selectedStudentId = student.id;
    if (updateId) studentIdController.text = student.id;
    if (updateName) studentNameController.text = student.name;
    if (!tuitionMode) return;
    final monthlyAmount = studentFeeType == StudentFeeType.hostel
        ? student.annualHostelFee / student.feeBillingMonths
        : student.monthlyTuition;
    tuitionPerMonthController.text = monthlyAmount.toStringAsFixed(0);
    _updateTuitionDescription();
  }

  void _updateTuitionDescription() {
    final months = selectedPaidMonths.length;
    if (studentNameController.text.trim().isNotEmpty) {
      final feeLabel = studentFeeType == StudentFeeType.hostel
          ? 'Hostel fee'
          : 'Tuition';
      descriptionController.text =
          '$feeLabel payment for ${studentNameController.text.trim()} ($months month${months == 1 ? '' : 's'})';
    }
  }

  Future<void> _selectRecurringMonths() async {
    final workingSelection = {...selectedPaidMonths};
    var pickerYear = entryDate.year;
    final result = await showDialog<Set<int>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(tuitionMode ? 'Select fee months' : 'Select months'),
          content: SizedBox(
            width: 360,
            height: 520,
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous year',
                      onPressed: () => setDialogState(() => pickerYear--),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        '$pickerYear',
                        textAlign: TextAlign.center,
                        style: AppText.titleLg(),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next year',
                      onPressed: () => setDialogState(() => pickerYear++),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: monthNames.length,
                    itemBuilder: (context, index) {
                      final month = index + 1;
                      final value = feeMonthKey(DateTime(pickerYear, month));
                      return CheckboxListTile(
                        value: workingSelection.contains(value),
                        title: Text(monthNames[index]),
                        subtitle: Text('$pickerYear'),
                        onChanged: (selected) {
                          setDialogState(() {
                            if (selected == true) {
                              workingSelection.add(value);
                            } else {
                              workingSelection.remove(value);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => setDialogState(workingSelection.clear),
              child: const Text('Clear'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: workingSelection.isEmpty
                  ? null
                  : () => Navigator.pop(context, workingSelection),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    setState(() {
      selectedPaidMonths
        ..clear()
        ..addAll(result);
      _updateTuitionDescription();
    });
  }

  Future<void> _selectEntryDate() async {
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (context) => _LedgerDayPicker(initial: entryDate),
    );
    if (selected == null) return;
    setState(() {
      entryDate = selected;
      _updateTuitionDescription();
    });
  }

  Future<void> _pickVoucher() async {
    final result = await FilePicker.pickFiles(
      withData: true,
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    final files =
        result?.files
            .where((file) => file.bytes != null && file.bytes!.isNotEmpty)
            .toList(growable: false) ??
        const <PlatformFile>[];
    if (files.isEmpty || !mounted) return;
    if (files.any((file) => file.size > 5 * 1024 * 1024)) {
      showErrorMessage(context, 'Choose images under 5 MB each.');
      return;
    }
    setState(() {
      for (final file in files) {
        receipts.add(Receipt(file.name, file.bytes!));
      }
    });
  }
}
