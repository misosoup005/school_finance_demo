import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'dart:typed_data';

import 'package:excel/excel.dart' as xlsx;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/csv_import.dart';
import '../data/finance_repository.dart';
import '../models/finance_models.dart';
import '../utils/app_style.dart';
import '../utils/formatters.dart';

part 'audit.dart';
part 'charts.dart';
part 'common.dart';
part 'dashboard.dart';
part 'date_pickers.dart';
part 'entry_details.dart';
part 'entry_form.dart';
part 'file_tools.dart';
part 'ledger.dart';
part 'metrics.dart';
part 'navigation.dart';
part 'permissions.dart';
part 'reports.dart';
part 'setup.dart';
part 'student_form.dart';
part 'students.dart';
part 'trends.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.repository,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final FinanceRepository repository;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedIndex = 0;
  String? selectedEntryId;
  String? selectedStudentId;
  String? selectedPermissionUsername;
  String _studentStatusFilter = 'all';
  bool _showDashboardAlertPanel = true;
  final _dashboardKey = GlobalKey<DashboardPageState>();

  static const pageTitles = [
    'Dashboard',
    'General Ledger',
    'Financial Reports',
    'Students',
    'Accounts & Categories',
    'Permissions',
    'Audit Trail',
  ];

  static const pageSubtitles = [
    'Monthly cash flow and fee collection',
    'Review and edit every recorded transaction',
    'Understand cash flow across any reporting period',
    'Review student records and fee history',
    'Manage the structure of your financial records',
    'Customize account access and category permissions',
    'Track changes and system activity',
  ];

  static const pagePermissions = [
    AppPermission.dashboard,
    AppPermission.ledger,
    AppPermission.reports,
    AppPermission.students,
    AppPermission.setup,
    AppPermission.manageUsers,
    AppPermission.audit,
  ];

  Future<void> _chooseRole() async {
    final repository = widget.repository;
    final username = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Preview a role'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: Text(
              'Only use fictional data. Reload the page to reset the demo.',
            ),
          ),
          for (final account in repository.staffAccounts)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(account.displayName),
              subtitle: Text(account.role),
              trailing: account.username == repository.currentUsername
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.pop(context, account.username),
            ),
        ],
      ),
    );
    if (!mounted || username == null) return;
    setState(() {
      selectedIndex = 0;
      selectedStudentId = null;
      selectedEntryId = null;
      selectedPermissionUsername = null;
      _studentStatusFilter = 'all';
    });
    repository.switchRole(username);
  }

  List<int> _visiblePageIndices() {
    final visible = <int>[];
    for (var index = 0; index < pagePermissions.length; index++) {
      if (widget.repository.can(pagePermissions[index])) visible.add(index);
    }
    return visible.isEmpty ? [0] : visible;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        final inspectedEntry = widget.repository.entries
            .where((entry) => entry.id == selectedEntryId)
            .firstOrNull;
        final selectedStudent = selectedStudentId == null
            ? null
            : widget.repository.studentById(selectedStudentId!);
        if (selectedPermissionUsername != null &&
            !widget.repository.staffAccounts.any(
              (account) => account.username == selectedPermissionUsername,
            )) {
          selectedPermissionUsername = null;
        }
        selectedPermissionUsername ??= widget.repository.staffAccounts.isEmpty
            ? null
            : widget.repository.staffAccounts.first.username;
        return LayoutBuilder(
          builder: (context, constraints) {
            final useSidebar = constraints.maxWidth >= 900;
            final useInspector = constraints.maxWidth >= 1180;

            final visiblePageIndices = _visiblePageIndices();
            final effectiveSelectedIndex =
                visiblePageIndices.contains(selectedIndex)
                ? selectedIndex
                : visiblePageIndices.first;
            final pages = [
              DashboardPage(
                key: _dashboardKey,
                repository: widget.repository,
                showInlineAlerts: !useInspector,
                onNavigateToStudents: (statusFilter) => setState(() {
                  selectedIndex = 3;
                  _studentStatusFilter = statusFilter;
                }),
              ),
              TransactionsPage(
                repository: widget.repository,
                selectedEntryId: selectedEntryId,
                hasInspector: useInspector,
                onEntrySelected: (entry) =>
                    setState(() => selectedEntryId = entry.id),
              ),
              ReportsPage(repository: widget.repository),
              StudentsPage(
                repository: widget.repository,
                selectedStudentId: selectedStudent?.id,
                hasInspector: useInspector,
                initialStatusFilter: _studentStatusFilter,
                onStudentSelected: (student) =>
                    setState(() => selectedStudentId = student.id),
              ),
              SetupPage(
                repository: widget.repository,
                themeMode: widget.themeMode,
                onThemeModeChanged: widget.onThemeModeChanged,
              ),
              PermissionsPage(
                repository: widget.repository,
                selectedUsername: selectedPermissionUsername,
                hasInspector: useInspector,
                onSelected: (username) =>
                    setState(() => selectedPermissionUsername = username),
              ),
              AuditPage(repository: widget.repository),
            ];
            return Scaffold(
              extendBody: false,
              floatingActionButtonAnimator:
                  FloatingActionButtonAnimator.noAnimation,
              backgroundColor: Colors.transparent,
              body: Stack(
                children: [
                  const Positioned.fill(child: LiquidBackdrop()),
                  Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (useSidebar)
                              DesktopSidebar(
                                selectedIndex: effectiveSelectedIndex,
                                visibleIndices: visiblePageIndices,
                                currentUser: widget.repository.currentUser,
                                onSwitchRole: _chooseRole,
                                onSelected: (index) =>
                                    setState(() => selectedIndex = index),
                              ),
                            Expanded(
                              child: Stack(
                                children: [
                                  Column(
                                    children: [
                                      WorkspaceHeader(
                                        title:
                                            pageTitles[effectiveSelectedIndex],
                                        subtitle: useSidebar
                                            ? pageSubtitles[effectiveSelectedIndex]
                                            : 'Alderwick · Demo · ${widget.repository.currentPermissionProfile.role}',
                                        onNewEntry:
                                            useSidebar &&
                                                effectiveSelectedIndex == 0 &&
                                                widget.repository.can(
                                                  AppPermission.createEntries,
                                                )
                                            ? () => showEntryDialog(
                                                context,
                                                widget.repository,
                                              )
                                            : null,
                                        onSwitchRole: !useSidebar
                                            ? _chooseRole
                                            : null,
                                      ),
                                      Expanded(
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 220,
                                          ),
                                          transitionBuilder:
                                              (child, animation) =>
                                                  FadeTransition(
                                                    opacity: animation,
                                                    child: child,
                                                  ),
                                          child: KeyedSubtree(
                                            key: ValueKey<int>(
                                              effectiveSelectedIndex,
                                            ),
                                            child:
                                                pages[effectiveSelectedIndex],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (useInspector &&
                                      effectiveSelectedIndex == 0)
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      bottom: 0,
                                      child: Center(
                                        child: _AlertPanelToggle(
                                          isOpen: _showDashboardAlertPanel,
                                          alertCount: widget
                                              .repository
                                              .financeAlerts
                                              .length,
                                          onToggle: () => setState(
                                            () => _showDashboardAlertPanel =
                                                !_showDashboardAlertPanel,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Stack(
                              children: [
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  height: 84,
                                  child: ColoredBox(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                  ),
                                ),
                                SlidingPanel(
                                  visible:
                                      useInspector &&
                                      effectiveSelectedIndex == 0 &&
                                      _showDashboardAlertPanel,
                                  child: _AlertsSidePanel(
                                    alerts: widget.repository.financeAlerts,
                                    onClosed: () => setState(
                                      () => _showDashboardAlertPanel = false,
                                    ),
                                    onNavigateToStudents: (statusFilter) =>
                                        setState(() {
                                          selectedIndex = 3;
                                          _studentStatusFilter = statusFilter;
                                        }),
                                    onScrollToCollection: () => _dashboardKey
                                        .currentState
                                        ?.scrollToCollection(),
                                    onScrollToExpense: () => _dashboardKey
                                        .currentState
                                        ?.scrollToExpense(),
                                  ),
                                ),
                              ],
                            ),
                            SlidingPanel(
                              visible:
                                  useInspector &&
                                  effectiveSelectedIndex == 1 &&
                                  inspectedEntry != null,
                              child: inspectedEntry == null
                                  ? const SizedBox()
                                  : DesktopInspector(
                                      entry: inspectedEntry,
                                      repository: widget.repository,
                                      onClosed: () => setState(
                                        () => selectedEntryId = null,
                                      ),
                                    ),
                            ),
                            SlidingPanel(
                              visible:
                                  useInspector &&
                                  effectiveSelectedIndex == 3 &&
                                  selectedStudentId != null,
                              child: selectedStudent == null
                                  ? const SizedBox()
                                  : StudentInspector(
                                      student: selectedStudent,
                                      repository: widget.repository,
                                      onClosed: () => setState(
                                        () => selectedStudentId = null,
                                      ),
                                    ),
                            ),
                            SlidingPanel(
                              visible:
                                  useInspector &&
                                  effectiveSelectedIndex == 5 &&
                                  widget.repository.can(
                                    AppPermission.manageUsers,
                                  ) &&
                                  selectedPermissionUsername != null,
                              child: selectedPermissionUsername == null
                                  ? const SizedBox()
                                  : PermissionUserInspector(
                                      repository: widget.repository,
                                      selectedUsername:
                                          selectedPermissionUsername,
                                      onSelected: (username) => setState(
                                        () => selectedPermissionUsername =
                                            username,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              floatingActionButton:
                  !useSidebar &&
                      effectiveSelectedIndex == 0 &&
                      widget.repository.can(AppPermission.createEntries)
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 20, right: 20),
                      child: FadeIn(
                        child: GlowFloatingActionButton(
                          onPressed: () =>
                              showEntryDialog(context, widget.repository),
                        ),
                      ),
                    )
                  : null,
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endFloat,
              bottomNavigationBar: useSidebar
                  ? null
                  : MobileGlassNav(
                      selectedIndex: effectiveSelectedIndex,
                      visibleIndices: visiblePageIndices,
                      onSelected: (index) =>
                          setState(() => selectedIndex = index),
                    ),
            );
          },
        );
      },
    );
  }
}
