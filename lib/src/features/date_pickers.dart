part of 'home_shell.dart';

enum _DatePickerView { day, month, year }

class _LedgerDayPicker extends StatefulWidget {
  const _LedgerDayPicker({required this.initial});
  final DateTime initial;

  @override
  State<_LedgerDayPicker> createState() => _LedgerDayPickerState();
}

class _LedgerDayPickerState extends State<_LedgerDayPicker> {
  late DateTime _display;
  late DateTime _selected;
  _DatePickerView _view = _DatePickerView.day;

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
    _display = DateTime(widget.initial.year, widget.initial.month);
  }

  Widget _dayView(ColorScheme scheme) {
    final daysInMonth = DateTime(_display.year, _display.month + 1, 0).day;
    final firstWeekday = _display.weekday % 7;
    final today = DateTime.now();
    bool isSel(int d) =>
        _display.year == _selected.year &&
        _display.month == _selected.month &&
        d == _selected.day;
    bool isToday(int d) =>
        _display.year == today.year &&
        _display.month == today.month &&
        d == today.day;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
              .map(
                (h) => Expanded(
                  child: Center(
                    child: Text(
                      h,
                      style: AppText.caption(
                        color: scheme.onSurfaceVariant,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
          ),
          itemCount: firstWeekday + daysInMonth,
          itemBuilder: (context, index) {
            if (index < firstWeekday) return const SizedBox.shrink();
            final day = index - firstWeekday + 1;
            final sel = isSel(day);
            final tod = isToday(day);
            return GestureDetector(
              onTap: () => setState(
                () => _selected = DateTime(_display.year, _display.month, day),
              ),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: sel ? scheme.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: tod && !sel
                      ? Border.all(color: scheme.primary)
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style:
                        AppText.bodySm(
                          color: sel
                              ? scheme.onPrimary
                              : tod
                              ? scheme.primary
                              : scheme.onSurface,
                        ).copyWith(
                          fontWeight: sel || tod
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _monthView(ColorScheme scheme) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 12,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.4,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final month = index + 1;
        final sel = _display.year == _selected.year && month == _selected.month;
        return GestureDetector(
          onTap: () => setState(() {
            _display = DateTime(_display.year, month);
            _view = _DatePickerView.day;
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            decoration: BoxDecoration(
              color: sel ? scheme.primary : scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: sel ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: Center(
              child: Text(
                monthNames[index].substring(0, 3),
                style: AppText.bodySm(
                  color: sel ? scheme.onPrimary : scheme.onSurface,
                ).copyWith(fontWeight: sel ? FontWeight.w600 : FontWeight.w400),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _yearView(ColorScheme scheme) {
    final years = List.generate(21, (i) => _display.year - 10 + i);
    return SizedBox(
      height: 248,
      child: ListView.builder(
        itemCount: years.length,
        itemBuilder: (context, index) {
          final year = years[index];
          final sel = year == _display.year;
          return InkWell(
            onTap: () => setState(() {
              _display = DateTime(year, _display.month);
              _view = _DatePickerView.month;
            }),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: sel
                  ? BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              child: Text(
                '$year',
                textAlign: TextAlign.center,
                style: AppText.bodyMd(
                  color: sel ? scheme.primary : scheme.onSurface,
                ).copyWith(fontWeight: sel ? FontWeight.w600 : FontWeight.w400),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final headerLabel = switch (_view) {
      _DatePickerView.day =>
        '${monthNames[_display.month - 1]} ${_display.year}',
      _DatePickerView.month => '${_display.year}',
      _DatePickerView.year => 'Select Year',
    };

    final onPrev = switch (_view) {
      _DatePickerView.day => () => setState(
        () => _display = DateTime(_display.year, _display.month - 1),
      ),
      _DatePickerView.month => () => setState(
        () => _display = DateTime(_display.year - 1, _display.month),
      ),
      _DatePickerView.year => () => setState(
        () => _display = DateTime(_display.year - 1, _display.month),
      ),
    };
    final onNext = switch (_view) {
      _DatePickerView.day => () => setState(
        () => _display = DateTime(_display.year, _display.month + 1),
      ),
      _DatePickerView.month => () => setState(
        () => _display = DateTime(_display.year + 1, _display.month),
      ),
      _DatePickerView.year => () => setState(
        () => _display = DateTime(_display.year + 1, _display.month),
      ),
    };
    void Function()? onHeaderTap = switch (_view) {
      _DatePickerView.day => () => setState(
        () => _view = _DatePickerView.month,
      ),
      _DatePickerView.month => () => setState(
        () => _view = _DatePickerView.year,
      ),
      _DatePickerView.year => null,
    };

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      titlePadding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      title: Row(
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: IconButton(
              onPressed: onPrev,
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.chevron_left_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onHeaderTap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    headerLabel,
                    style: AppText.titleMd(color: scheme.onSurface),
                  ),
                  if (onHeaderTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(
            width: 36,
            height: 36,
            child: IconButton(
              onPressed: onNext,
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 280,
        child: switch (_view) {
          _DatePickerView.day => _dayView(scheme),
          _DatePickerView.month => _monthView(scheme),
          _DatePickerView.year => _yearView(scheme),
        },
      ),
      actions: [
        if (_view != _DatePickerView.day)
          TextButton(
            onPressed: () => setState(() {
              _view = _view == _DatePickerView.year
                  ? _DatePickerView.month
                  : _DatePickerView.day;
            }),
            child: const Text('Back'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        if (_view == _DatePickerView.day)
          FilledButton(
            onPressed: () => Navigator.pop(context, _selected),
            child: const Text('OK'),
          ),
      ],
    );
  }
}

class _LedgerMonthPicker extends StatefulWidget {
  const _LedgerMonthPicker({required this.initial});
  final DateTime initial;

  @override
  State<_LedgerMonthPicker> createState() => _LedgerMonthPickerState();
}

class _LedgerMonthPickerState extends State<_LedgerMonthPicker> {
  late int year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      title: Row(
        children: [
          IconButton(
            tooltip: 'Previous year',
            onPressed: () => setState(() => year--),
            icon: Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          ),
          Expanded(
            child: Text(
              '$year',
              textAlign: TextAlign.center,
              style: AppText.titleMd(color: scheme.onSurface),
            ),
          ),
          IconButton(
            tooltip: 'Next year',
            onPressed: () => setState(() => year++),
            icon: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          ),
        ],
      ),
      content: SizedBox(
        width: 280,
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 2.4,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemBuilder: (context, index) {
            final month = index + 1;
            final selected =
                year == widget.initial.year && month == widget.initial.month;
            return GestureDetector(
              onTap: () => Navigator.pop(context, DateTime(year, month)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                  ),
                ),
                child: Center(
                  child: Text(
                    monthNames[index].substring(0, 3),
                    style:
                        AppText.bodySm(
                          color: selected ? scheme.onPrimary : scheme.onSurface,
                        ).copyWith(
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _LedgerYearPicker extends StatelessWidget {
  const _LedgerYearPicker({required this.initial, required this.years});
  final int initial;
  final List<int> years;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveYears = years.isEmpty ? [DateTime.now().year] : years;
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      title: Text(
        'Choose year',
        style: AppText.titleMd(color: scheme.onSurface),
      ),
      content: SizedBox(
        width: 220,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final year in effectiveYears)
              InkWell(
                onTap: () => Navigator.pop(context, year),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: year == initial
                      ? BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        )
                      : null,
                  child: Text(
                    '$year',
                    style:
                        AppText.bodyMd(
                          color: year == initial
                              ? scheme.primary
                              : scheme.onSurface,
                        ).copyWith(
                          fontWeight: year == initial
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
