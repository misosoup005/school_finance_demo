part of 'home_shell.dart';

class AuditPage extends StatelessWidget {
  const AuditPage({super.key, required this.repository});

  final FinanceRepository repository;

  Color _eventColor(String action) {
    final a = action.toLowerCase();
    if (a.contains('delet') || a.contains('remov')) return colorExpense;
    if (a.contains('creat') || a.contains('add') || a.contains('import')) {
      return colorIncome;
    }
    if (a.contains('edit') || a.contains('updat') || a.contains('chang')) {
      return colorWarning;
    }
    return const Color(0xff6366f1);
  }

  IconData _eventIcon(String action) {
    final a = action.toLowerCase();
    if (a.contains('delet') || a.contains('remov')) return Icons.delete_outline;
    if (a.contains('creat') || a.contains('add')) {
      return Icons.add_circle_outline;
    }
    if (a.contains('import')) return Icons.upload_file_outlined;
    if (a.contains('edit') || a.contains('updat')) return Icons.edit_outlined;
    if (a.contains('login') || a.contains('sign')) return Icons.login_rounded;
    return Icons.verified_user_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final events = repository.auditEvents;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        SectionHeader(title: 'Audit Trail (${events.length})'),
        if (events.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 36,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 10),
                Text(
                  'No audit events yet.',
                  style: AppText.bodyMd(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                for (var i = 0; i < events.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 68,
                      color: scheme.outlineVariant,
                    ),
                  _AuditRow(
                    event: events[i],
                    color: _eventColor(events[i].action),
                    icon: _eventIcon(events[i].action),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({
    required this.event,
    required this.color,
    required this.icon,
  });

  final dynamic event;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 76,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.action,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleMd(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${event.actor}${event.detail.isNotEmpty ? ' · ${event.detail}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyMd(
                      color: scheme.onSurfaceVariant,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              shortDateTime(event.createdAt),
              style: AppText.bodySm(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }
}
