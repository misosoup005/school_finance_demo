part of 'home_shell.dart';

class PermissionUserInspector extends StatelessWidget {
  const PermissionUserInspector({
    super.key,
    required this.repository,
    required this.selectedUsername,
    required this.onSelected,
    this.width = 330,
  });

  final FinanceRepository repository;
  final String? selectedUsername;
  final ValueChanged<String> onSelected;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(left: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Users',
                style: AppText.titleMd(color: scheme.onSurface),
              ),
            ),
          ),
          Expanded(
            child: repository.staffAccounts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          size: 36,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No users yet.',
                          style: AppText.bodyMd(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: repository.staffAccounts.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      indent: 68,
                      color: scheme.outlineVariant,
                    ),
                    itemBuilder: (context, index) {
                      final account = repository.staffAccounts[index];
                      final selected = account.username == selectedUsername;
                      return InkWell(
                        onTap: () => onSelected(account.username),
                        child: Container(
                          height: 72,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          color: selected
                              ? scheme.primary.withValues(alpha: 0.08)
                              : Colors.transparent,
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: scheme.primary.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    (account.displayName.isNotEmpty
                                            ? account.displayName[0]
                                            : '?')
                                        .toUpperCase(),
                                    style: AppText.titleMd(
                                      color: scheme.primary,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      account.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.titleMd(
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${account.username} · ${account.role}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.bodyMd(
                                        color: scheme.onSurfaceVariant,
                                      ).copyWith(fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Add User pinned at bottom, matching inspector action button style
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: FilledButton.icon(
              onPressed: () => showUserAccountDialog(context, repository),
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 16),
              label: const Text('Add User'),
            ),
          ),
        ],
      ),
    );
  }
}

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({
    super.key,
    required this.repository,
    required this.selectedUsername,
    required this.hasInspector,
    required this.onSelected,
  });

  final FinanceRepository repository;
  final String? selectedUsername;
  final bool hasInspector;
  final ValueChanged<String> onSelected;

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  @override
  Widget build(BuildContext context) {
    final repository = widget.repository;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (repository.can(AppPermission.manageUsers))
          _UserPermissionsSection(
            repository: repository,
            selectedUsername: widget.selectedUsername,
            hasInspector: widget.hasInspector,
            onSelected: widget.onSelected,
          ),
      ],
    );
  }
}

class _UserPermissionsSection extends StatelessWidget {
  const _UserPermissionsSection({
    required this.repository,
    required this.selectedUsername,
    required this.hasInspector,
    required this.onSelected,
  });

  final FinanceRepository repository;
  final String? selectedUsername;
  final bool hasInspector;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final selectedProfile = selectedUsername == null
        ? null
        : repository.permissionProfileFor(selectedUsername!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'User Permissions',
          action: FilledButton.icon(
            onPressed: () => showUserAccountDialog(context, repository),
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: const Text('Add User'),
          ),
        ),
        const SizedBox(height: 12),
        if (hasInspector)
          selectedProfile == null
              ? Builder(
                  builder: (context) {
                    final scheme = Theme.of(context).colorScheme;
                    return Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 36,
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Select a user from the panel',
                            style: AppText.bodyMd(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              : _PermissionEditor(
                  repository: repository,
                  profile: selectedProfile,
                  showAccountActions: true,
                )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 900;
              final scheme = Theme.of(context).colorScheme;
              final users = Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    for (
                      var i = 0;
                      i < repository.staffAccounts.length;
                      i++
                    ) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: 68,
                          color: scheme.outlineVariant,
                        ),
                      Builder(
                        builder: (context) {
                          final account = repository.staffAccounts[i];
                          final sel = account.username == selectedUsername;
                          return InkWell(
                            onTap: compact
                                ? () => showPermissionEditorDialog(
                                    context,
                                    repository,
                                    repository.permissionProfileFor(
                                      account.username,
                                    ),
                                  )
                                : () => onSelected(account.username),
                            child: Container(
                              height: 72,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              color: sel
                                  ? scheme.primary.withValues(alpha: 0.08)
                                  : Colors.transparent,
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: scheme.primary.withValues(
                                        alpha: 0.10,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        (account.displayName.isNotEmpty
                                                ? account.displayName[0]
                                                : '?')
                                            .toUpperCase(),
                                        style: AppText.titleMd(
                                          color: scheme.primary,
                                        ).copyWith(fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          account.displayName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppText.titleMd(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${account.username} · ${account.role}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              AppText.bodyMd(
                                                color: scheme.onSurfaceVariant,
                                              ).copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              );
              if (compact) return users;
              final editor = selectedProfile == null
                  ? Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 36,
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Select a user to edit permissions',
                            style: AppText.bodyMd(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _PermissionEditor(
                      repository: repository,
                      profile: selectedProfile,
                      showAccountActions: true,
                    );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 330, child: users),
                  const SizedBox(width: 16),
                  Expanded(child: editor),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _PermissionEditor extends StatelessWidget {
  const _PermissionEditor({
    required this.repository,
    required this.profile,
    this.showAccountActions = false,
  });

  final FinanceRepository repository;
  final UserPermissionProfile profile;
  final bool showAccountActions;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repository,
      builder: (context, _) {
        final activeProfile = repository.permissionProfileFor(profile.username);
        return _PermissionEditorContent(
          repository: repository,
          profile: activeProfile,
          showAccountActions: showAccountActions,
        );
      },
    );
  }
}

class _PermissionEditorContent extends StatelessWidget {
  const _PermissionEditorContent({
    required this.repository,
    required this.profile,
    required this.showAccountActions,
  });

  final FinanceRepository repository;
  final UserPermissionProfile profile;
  final bool showAccountActions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final sectionLabel = AppText.bodyMd(
      color: scheme.onSurfaceVariant,
    ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6);

    Future<void> confirmToggle(
      String actionText,
      VoidCallback onConfirm,
    ) async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Permission Change'),
          content: Text('Are you sure you want to $actionText?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ScaleOnPress(
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirm'),
              ),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        onConfirm();
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Center(
                  child: Text(
                    (profile.displayName.isNotEmpty
                            ? profile.displayName[0]
                            : '?')
                        .toUpperCase(),
                    style: AppText.titleLg(
                      color: scheme.primary,
                    ).copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      style: AppText.titleLg(color: scheme.onSurface),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            profile.role,
                            style: AppText.caption(
                              color: scheme.primary,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '@${profile.username}',
                          style: AppText.caption(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (showAccountActions) ...[
                IconButton(
                  tooltip: 'Edit user',
                  onPressed: () => showUserAccountDialog(
                    context,
                    repository,
                    profile: profile,
                  ),
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 17,
                    color: scheme.onSurfaceVariant,
                  ),
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Delete user',
                  onPressed: profile.username == 'admin'
                      ? null
                      : () => confirmDeleteUser(context, repository, profile),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 17,
                    color: colorExpense,
                  ),
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),

        Text('APP ACCESS', style: sectionLabel),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final permission in AppPermission.values)
                _PermChip(
                  label: permissionLabel(permission),
                  icon: permissionIcon(permission),
                  selected: profile.permissions.contains(permission),
                  locked:
                      profile.isAdmin ||
                      permission == AppPermission.manageUsers,
                  onTap: () {
                    final latest = repository.permissionProfileFor(
                      profile.username,
                    );
                    final next = {...latest.permissions};
                    if (latest.permissions.contains(permission)) {
                      next.remove(permission);
                    } else {
                      next.add(permission);
                    }
                    unawaited(
                      repository
                          .updatePermissionProfile(
                            latest.copyWith(permissions: next),
                          )
                          .catchError((error) {
                            if (context.mounted) {
                              showErrorMessage(context, error);
                            }
                          }),
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        Text('CATEGORY PERMISSIONS', style: sectionLabel),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              // Header row
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(10),
                  ),
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    const Expanded(child: SizedBox()),
                    SizedBox(
                      width: 64,
                      child: Center(
                        child: Text(
                          'Access',
                          style: AppText.bodySm(
                            color: scheme.onSurfaceVariant,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 64,
                      child: Center(
                        child: Text(
                          'Edit',
                          style: AppText.bodySm(
                            color: scheme.onSurfaceVariant,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < repository.categories.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, indent: 62, color: scheme.outlineVariant),
                _CategoryPermRow(
                  category: repository.categories[i],
                  hasAccess: profile.allowedCategoryIds.contains(
                    repository.categories[i].id,
                  ),
                  canEdit: profile.editableCategoryIds.contains(
                    repository.categories[i].id,
                  ),
                  onToggleAccess: profile.isAdmin
                      ? null
                      : () {
                          final cat = repository.categories[i];
                          final hasAccess = profile.allowedCategoryIds.contains(
                            cat.id,
                          );
                          final verb = hasAccess
                              ? 'revoke category access to'
                              : 'grant category access to';
                          final actionText =
                              "$verb '${cat.name}' for ${profile.displayName}";
                          unawaited(
                            confirmToggle(actionText, () {
                              final latest = repository.permissionProfileFor(
                                profile.username,
                              );
                              final allowed = {...latest.allowedCategoryIds};
                              final editable = {...latest.editableCategoryIds};
                              if (allowed.contains(cat.id)) {
                                allowed.remove(cat.id);
                                editable.remove(cat.id);
                              } else {
                                allowed.add(cat.id);
                              }
                              unawaited(
                                repository
                                    .updatePermissionProfile(
                                      latest.copyWith(
                                        allowedCategoryIds: allowed,
                                        editableCategoryIds: editable,
                                      ),
                                    )
                                    .catchError((error) {
                                      if (context.mounted) {
                                        showErrorMessage(context, error);
                                      }
                                    }),
                              );
                            }),
                          );
                        },
                  onToggleEdit:
                      !profile.isAdmin &&
                          profile.allowedCategoryIds.contains(
                            repository.categories[i].id,
                          )
                      ? () {
                          final cat = repository.categories[i];
                          final canEdit = profile.editableCategoryIds.contains(
                            cat.id,
                          );
                          final verb = canEdit
                              ? 'revoke category editing access to'
                              : 'grant category editing access to';
                          final actionText =
                              "$verb '${cat.name}' for ${profile.displayName}";
                          unawaited(
                            confirmToggle(actionText, () {
                              final latest = repository.permissionProfileFor(
                                profile.username,
                              );
                              final allowed = {...latest.allowedCategoryIds}
                                ..add(cat.id);
                              final editable = {...latest.editableCategoryIds};
                              if (editable.contains(cat.id)) {
                                editable.remove(cat.id);
                              } else {
                                editable.add(cat.id);
                              }
                              unawaited(
                                repository
                                    .updatePermissionProfile(
                                      latest.copyWith(
                                        allowedCategoryIds: allowed,
                                        editableCategoryIds: editable,
                                      ),
                                    )
                                    .catchError((error) {
                                      if (context.mounted) {
                                        showErrorMessage(context, error);
                                      }
                                    }),
                              );
                            }),
                          );
                        }
                      : null,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PermChip extends StatelessWidget {
  const _PermChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = selected
        ? scheme.onPrimary
        : locked
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: locked ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerLow,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_rounded : icon,
              size: 14,
              color: textColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.bodyMd(
                color: textColor,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            if (locked)
              Padding(
                padding: const EdgeInsets.only(left: 5),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 11,
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPermRow extends StatelessWidget {
  const _CategoryPermRow({
    required this.category,
    required this.hasAccess,
    required this.canEdit,
    required this.onToggleAccess,
    required this.onToggleEdit,
  });

  final FinanceCategory category;
  final bool hasAccess;
  final bool canEdit;
  final VoidCallback? onToggleAccess;
  final VoidCallback? onToggleEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final typeColor = _entryTypeColor(category.type);
    final iconColor = hasAccess
        ? typeColor
        : scheme.onSurfaceVariant.withValues(alpha: 0.35);
    final labelColor = hasAccess
        ? typeColor
        : scheme.onSurfaceVariant.withValues(alpha: 0.45);
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                financeIcon(category.iconKey),
                size: 17,
                color: iconColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleMd(
                      color: hasAccess
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _entryTypeLabel(category.type),
                    style: AppText.bodySm(
                      color: labelColor,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            // Access toggle
            SizedBox(
              width: 64,
              child: Center(
                child: _PermToggle(
                  active: hasAccess,
                  activeColor: colorIncome,
                  icon: hasAccess
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_outlined,
                  onTap: onToggleAccess,
                ),
              ),
            ),
            // Edit toggle
            SizedBox(
              width: 64,
              child: Center(
                child: _PermToggle(
                  active: canEdit,
                  activeColor: colorWarning,
                  icon: canEdit ? Icons.edit_rounded : Icons.edit_off_outlined,
                  onTap: onToggleEdit,
                  disabled: !hasAccess,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermToggle extends StatelessWidget {
  const _PermToggle({
    required this.active,
    required this.activeColor,
    required this.icon,
    required this.onTap,
    this.disabled = false,
  });

  final bool active;
  final Color activeColor;
  final IconData icon;
  final VoidCallback? onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: disabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: active
              ? activeColor.withValues(alpha: 0.12)
              : disabled
              ? Colors.transparent
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active
                ? activeColor.withValues(alpha: 0.35)
                : disabled
                ? Colors.transparent
                : scheme.outlineVariant,
          ),
        ),
        child: Icon(
          icon,
          size: 15,
          color: active
              ? activeColor
              : disabled
              ? scheme.onSurfaceVariant.withValues(alpha: 0.25)
              : scheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

Future<void> showPermissionEditorDialog(
  BuildContext context,
  FinanceRepository repository,
  UserPermissionProfile profile,
) {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('User Permissions'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: _PermissionEditor(
            repository: repository,
            profile: profile,
            showAccountActions: true,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}

Future<void> showUserAccountDialog(
  BuildContext context,
  FinanceRepository repository, {
  UserPermissionProfile? profile,
}) {
  final editing = profile != null;
  final username = TextEditingController(text: profile?.username ?? '');
  final displayName = TextEditingController(text: profile?.displayName ?? '');
  final role = TextEditingController(text: profile?.role ?? 'Staff');

  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(editing ? 'Edit User' : 'Add User'),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: username,
                enabled: !editing,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: displayName,
                decoration: const InputDecoration(labelText: 'Display name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: role,
                decoration: const InputDecoration(labelText: 'Role'),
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
            try {
              if (editing) {
                await repository.updateUserAccount(
                  username: profile.username,
                  displayName: displayName.text,
                  role: role.text,
                );
              } else {
                await repository.addUserAccount(
                  username: username.text,
                  displayName: displayName.text,
                  role: role.text,
                );
              }
              if (context.mounted) Navigator.pop(context);
            } catch (error) {
              if (context.mounted) showErrorMessage(context, error);
            }
          },
          child: Text(editing ? 'Save' : 'Create'),
        ),
      ],
    ),
  );
}

Future<void> confirmDeleteUser(
  BuildContext context,
  FinanceRepository repository,
  UserPermissionProfile profile,
) {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete User'),
      content: Text('Delete ${profile.displayName}?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xffd93025),
          ),
          onPressed: () async {
            try {
              await repository.deleteUserAccount(profile.username);
              if (context.mounted) Navigator.pop(context);
            } catch (error) {
              if (context.mounted) showErrorMessage(context, error);
            }
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

String permissionLabel(AppPermission permission) {
  return switch (permission) {
    AppPermission.dashboard => 'Dashboard',
    AppPermission.ledger => 'Ledger',
    AppPermission.reports => 'Reports',
    AppPermission.students => 'Students',
    AppPermission.setup => 'Setup',
    AppPermission.audit => 'Audit',
    AppPermission.createEntries => 'Create Entries',
    AppPermission.editEntries => 'Edit Entries',
    AppPermission.deleteEntries => 'Delete Entries',
    AppPermission.manageStudents => 'Manage Students',
    AppPermission.manageAccounts => 'Manage Accounts',
    AppPermission.manageCategories => 'Manage Categories',
    AppPermission.manageUsers => 'Manage Users',
  };
}

IconData permissionIcon(AppPermission permission) {
  return switch (permission) {
    AppPermission.dashboard => Icons.dashboard_outlined,
    AppPermission.ledger => Icons.receipt_long_outlined,
    AppPermission.reports => Icons.bar_chart_rounded,
    AppPermission.students => Icons.school_outlined,
    AppPermission.setup => Icons.settings_outlined,
    AppPermission.audit => Icons.verified_user_outlined,
    AppPermission.createEntries => Icons.add_circle_outline,
    AppPermission.editEntries => Icons.edit_outlined,
    AppPermission.deleteEntries => Icons.delete_outline,
    AppPermission.manageStudents => Icons.school_outlined,
    AppPermission.manageAccounts => Icons.account_balance_wallet_outlined,
    AppPermission.manageCategories => Icons.category_outlined,
    AppPermission.manageUsers => Icons.manage_accounts_outlined,
  };
}
