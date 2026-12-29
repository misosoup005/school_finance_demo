part of 'home_shell.dart';

class SetupPage extends StatelessWidget {
  const SetupPage({
    super.key,
    required this.repository,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final FinanceRepository repository;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final canManageAccounts = repository.can(AppPermission.manageAccounts);
    final canManageCategories = repository.can(AppPermission.manageCategories);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SectionHeader(title: 'Appearance'),
        Builder(
          builder: (context) {
            final scheme = Theme.of(context).colorScheme;
            final isDark = themeMode == ThemeMode.dark;
            return Material(
              color: scheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: scheme.outlineVariant),
              ),
              child: SwitchListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                secondary: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark
                        ? scheme.primary.withValues(alpha: 0.12)
                        : scheme.onSurfaceVariant.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 18,
                    color: isDark ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
                title: Text(
                  'Dark Mode',
                  style: AppText.titleMd(color: scheme.onSurface),
                ),
                subtitle: Text(
                  'Switch to a darker app theme.',
                  style: AppText.bodyMd(color: scheme.onSurfaceVariant),
                ),
                value: isDark,
                activeThumbColor: scheme.primary,
                onChanged: (enabled) => onThemeModeChanged(
                  enabled ? ThemeMode.dark : ThemeMode.light,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Data Tools',
          action: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: repository.can(AppPermission.ledger)
                    ? () => exportLedgerExcel(context, repository)
                    : null,
                icon: const Icon(Icons.table_view_outlined),
                label: const Text('Excel Export'),
              ),
              OutlinedButton.icon(
                onPressed: repository.canExportFullBackup
                    ? () => backupDatabase(context, repository)
                    : null,
                icon: const Icon(Icons.backup_outlined),
                label: const Text('Export demo data'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'CSV Import'),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final cards = [
              _CsvImportCard(
                icon: Icons.people_outline,
                title: 'Students',
                description:
                    'Use fictional records only. Download a template to try an import.',
                onDownloadTemplate: () => downloadCsvTemplate(
                  context,
                  fileName: 'student-import-template.csv',
                  contents: studentCsvTemplate(),
                ),
                onImport: repository.can(AppPermission.manageStudents)
                    ? () => importStudentsCsv(context, repository)
                    : null,
              ),
              _CsvImportCard(
                icon: Icons.receipt_long_outlined,
                title: 'Ledger',
                description:
                    'Import dated transactions and tuition payments. Payment frequency, covered months, and installment type are optional.',
                onDownloadTemplate: () => downloadCsvTemplate(
                  context,
                  fileName: 'ledger-import-template.csv',
                  contents: ledgerCsvTemplate(),
                ),
                onImport: repository.can(AppPermission.createEntries)
                    ? () => importLedgerCsv(context, repository)
                    : null,
              ),
            ];
            if (constraints.maxWidth < 760) {
              return Column(
                children: [cards[0], const SizedBox(height: 12), cards[1]],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 12),
                Expanded(child: cards[1]),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Accounts',
          action: FilledButton.icon(
            onPressed: canManageAccounts
                ? () => showAccountDialog(context, repository)
                : null,
            icon: const Icon(Icons.add),
            label: const Text('Add Account'),
          ),
        ),
        GridWrap(
          children: [
            for (final account in repository.accounts)
              AccountCard(
                account: account,
                onDelete: canManageAccounts
                    ? () async {
                        try {
                          await repository.deleteAccount(account.id);
                        } catch (error) {
                          if (context.mounted) showErrorMessage(context, error);
                        }
                      }
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Categories',
          action: FilledButton.icon(
            onPressed: canManageCategories
                ? () => showCategoryDialog(context, repository)
                : null,
            icon: const Icon(Icons.add),
            label: const Text('Add Category'),
          ),
        ),
        Builder(
          builder: (context) {
            final scheme = Theme.of(context).colorScheme;
            final cats = repository.categories;
            return Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < cats.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 68,
                        color: scheme.outlineVariant,
                      ),
                    _SetupRow(
                      icon: financeIcon(cats[i].iconKey),
                      iconColor: _entryTypeColor(cats[i].type),
                      title: cats[i].name,
                      subtitle: _entryTypeLabel(cats[i].type),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit category',
                            onPressed:
                                canManageCategories &&
                                    repository.canEditCategory(cats[i])
                                ? () => showCategoryDialog(
                                    context,
                                    repository,
                                    category: cats[i],
                                  )
                                : null,
                            icon: Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                            padding: const EdgeInsets.all(8),
                            constraints: const BoxConstraints(),
                          ),
                          IconButton(
                            tooltip: 'Delete category',
                            onPressed:
                                canManageCategories &&
                                    repository.canEditCategory(cats[i])
                                ? () async {
                                    try {
                                      await repository.deleteCategory(
                                        cats[i].name,
                                      );
                                    } catch (error) {
                                      if (context.mounted) {
                                        showErrorMessage(context, error);
                                      }
                                    }
                                  }
                                : null,
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: colorExpense,
                            ),
                            padding: const EdgeInsets.all(8),
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 72,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.titleMd(color: scheme.onSurface)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppText.bodyMd(
                      color: scheme.onSurfaceVariant,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _CsvImportCard extends StatelessWidget {
  const _CsvImportCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onDownloadTemplate,
    required this.onImport,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onDownloadTemplate;
  final VoidCallback? onImport;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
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
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: scheme.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: AppText.titleMd(
                  color: scheme.onSurface,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: AppText.bodyMd(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onDownloadTemplate,
                icon: const Icon(Icons.download_outlined, size: 16),
                label: const Text('Template'),
              ),
              FilledButton.icon(
                onPressed: onImport,
                icon: const Icon(Icons.upload_file_outlined, size: 16),
                label: const Text('Upload CSV'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> showAccountDialog(
  BuildContext context,
  FinanceRepository repository,
) {
  final name = TextEditingController();
  final kind = TextEditingController(text: 'Cash');
  final balance = TextEditingController(text: '0');
  var iconKey = 'cash';
  return showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Add Account'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Account name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: kind,
                  decoration: const InputDecoration(labelText: 'Account type'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: balance,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Opening balance',
                  ),
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Choose icon'),
                ),
                const SizedBox(height: 8),
                iconPicker(
                  selectedKey: iconKey,
                  onSelected: (value) => setDialogState(() => iconKey = value),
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
              final accountName = name.text.trim();
              final openingBalance = double.tryParse(balance.text.trim());
              if (accountName.isEmpty || openingBalance == null) return;
              try {
                await repository.addAccount(
                  name: accountName,
                  kind: kind.text.trim().isEmpty ? 'Other' : kind.text.trim(),
                  iconKey: iconKey,
                  openingBalance: openingBalance,
                );
                if (context.mounted) Navigator.pop(context);
              } catch (error) {
                if (context.mounted) showErrorMessage(context, error);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ),
  );
}

Future<void> showCategoryDialog(
  BuildContext context,
  FinanceRepository repository, {
  FinanceCategory? category,
}) {
  final editing = category != null;
  final name = TextEditingController(text: category?.name ?? '');
  var type = category?.type ?? LedgerEntryType.expense;
  var iconKey = category?.iconKey ?? 'money_bag';
  return showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(editing ? 'Edit Category' : 'Add Category'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Category name'),
                ),
                const SizedBox(height: 12),
                _EntryTypePicker(
                  selected: type,
                  includeTransfer: false,
                  onSelected: (value) => setDialogState(() => type = value),
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Choose icon'),
                ),
                const SizedBox(height: 8),
                iconPicker(
                  selectedKey: iconKey,
                  onSelected: (value) => setDialogState(() => iconKey = value),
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
              final categoryName = name.text.trim();
              if (categoryName.isEmpty) return;
              try {
                if (editing) {
                  await repository.updateCategory(
                    id: category.id,
                    name: categoryName,
                    type: type,
                    iconKey: iconKey,
                  );
                } else {
                  await repository.addCategory(
                    name: categoryName,
                    type: type,
                    iconKey: iconKey,
                  );
                }
                if (context.mounted) Navigator.pop(context);
              } catch (error) {
                if (context.mounted) showErrorMessage(context, error);
              }
            },
            child: Text(editing ? 'Save' : 'Add'),
          ),
        ],
      ),
    ),
  );
}
