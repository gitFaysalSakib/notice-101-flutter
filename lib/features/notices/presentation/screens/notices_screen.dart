import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/async_value_widget.dart';
import '../../data/models/notice_model.dart';
import '../../domain/entities/notice_tab.dart';
import '../providers/notices_provider.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_skeleton_list.dart';
import '../widgets/notices_empty_state.dart';
import '../widgets/notices_error_state.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesProvider);
    final unreadAsync = ref.watch(unreadNoticesProvider);
    final hasUnread = noticesAsync.asData?.value.notices.any((n) => !n.isRead) ?? false;

    return DefaultTabController(
      length: NoticeTab.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppConstants.appName),
          actions: [
            IconButton(
              tooltip: 'Mark all read',
              onPressed: hasUnread
                  ? () => _onMarkAllRead(context, ref)
                  : null,
              icon: const Icon(Icons.done_all),
            ),
            IconButton(
              tooltip: 'Refresh notices',
              onPressed: () {
                ref.read(noticesProvider.notifier).refresh();
                ref.read(unreadNoticesProvider.notifier).refresh();
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            tabs: [for (final tab in NoticeTab.values) Tab(text: tab.label)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final tab in NoticeTab.values)
              if (tab == NoticeTab.unread)
                _NoticeTabBody(
                  tab: tab,
                  feedAsync: unreadAsync,
                  onRefresh: () =>
                      ref.read(unreadNoticesProvider.notifier).refresh(),
                  onNoticeTap: (notice) => _onNoticeTap(context, ref, notice),
                )
              else
                _NoticeTabBody(
                  tab: tab,
                  feedAsync: noticesAsync,
                  onRefresh: () =>
                      ref.read(noticesProvider.notifier).refresh(),
                  onNoticeTap: (notice) => _onNoticeTap(context, ref, notice),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _onMarkAllRead(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final updated = await ref.read(noticesProvider.notifier).markAllAsRead();
      messenger.showSnackBar(
        SnackBar(content: Text('Marked $updated notices as read')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _onNoticeTap(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    if (!notice.isRead) {
      await ref.read(noticesProvider.notifier).markAsRead(notice.id);
    }
  }
}

class _NoticeTabBody extends StatelessWidget {
  const _NoticeTabBody({
    required this.tab,
    required this.feedAsync,
    required this.onRefresh,
    required this.onNoticeTap,
  });

  final NoticeTab tab;
  final AsyncValue<NoticesFeed> feedAsync;
  final Future<void> Function() onRefresh;
  final void Function(Notice notice) onNoticeTap;

  @override
  Widget build(BuildContext context) {
    return AsyncValueWidget<NoticesFeed>(
      value: feedAsync,
      loading: () => const NoticesSkeletonList(),
      error: (error, _) => NoticesErrorState(
        error: error,
        onRetry: onRefresh,
      ),
      data: (feed) {
        final notices = tab == NoticeTab.unread
            ? feed.notices
            : feed.notices.where(tab.matches).toList();

        if (notices.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: NoticesEmptyState(
                      tab: tab,
                      onRefresh: onRefresh,
                    ),
                  ),
                );
              },
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notices.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final notice = notices[index];
              return NoticeCard(
                notice: notice,
                onTap: () => onNoticeTap(notice),
              );
            },
          ),
        );
      },
    );
  }
}
