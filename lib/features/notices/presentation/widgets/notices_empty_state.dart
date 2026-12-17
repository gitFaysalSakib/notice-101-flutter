import 'package:flutter/material.dart';

import '../../domain/entities/notice_tab.dart';

/// Empty-state UI displayed when a notice tab has no items to show.
class NoticesEmptyState extends StatelessWidget {
  const NoticesEmptyState({
    super.key,
    required this.tab,
    required this.onRefresh,
  });

  final NoticeTab tab;
  final VoidCallback onRefresh;

  String get _title => switch (tab) {
        NoticeTab.all => 'No notices yet',
        NoticeTab.unread => 'No unread notices',
        NoticeTab.exams => 'No exam notices',
        NoticeTab.classes => 'No class notices',
      };

  String get _subtitle => switch (tab) {
        NoticeTab.all => 'New announcements will appear here when published.',
        NoticeTab.unread => "You're all caught up on your notices.",
        NoticeTab.exams => 'Exam schedules and reminders will show up here.',
        NoticeTab.classes => 'Class updates and schedule changes will appear here.',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_none_outlined,
                size: 36,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}

