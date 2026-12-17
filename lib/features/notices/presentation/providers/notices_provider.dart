import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/mock_notice_api_datasource.dart';
import '../../data/datasources/mock_notice_dio_adapter.dart';
import '../../data/models/notice_model.dart';
import '../../data/repositories/notice_repository.dart';

/// Provides [NoticeRepository] backed by [Dio] and [MockNoticeDioAdapter].
final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.noticeboard.local'));
  dio.httpClientAdapter = MockNoticeDioAdapter(
    ref.watch(assetBundleProvider),
    ref.watch(currentTimeProvider),
    ref.watch(connectivityCheckProvider),
  );

  return NoticeRepository(MockNoticeApiDataSource(dio));
}, name: 'noticeRepositoryProvider');

/// Manages all notices (`GET /notices`) and read mutations.
class NoticesNotifier extends AsyncNotifier<NoticesFeed> {
  @override
  Future<NoticesFeed> build() {
    return ref.watch(noticeRepositoryProvider).fetchNotices();
  }

  /// Re-fetches `GET /notices`.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(noticeRepositoryProvider).fetchNotices(),
    );
  }

  /// Marks a single notice as read (`POST /notices/{id}/read`) and syncs state.
  Future<void> markAsRead(String id) async {
    await ref.read(noticeRepositoryProvider).markAsRead(id);

    final currentFeed = state.asData?.value;
    if (currentFeed != null) {
      state = AsyncValue.data(
        NoticesFeed(
          serverTime: currentFeed.serverTime,
          notices: [
            for (final notice in currentFeed.notices)
              if (notice.id == id) notice.copyWith(isRead: true) else notice,
          ],
        ),
      );
    }

    ref.read(unreadNoticesProvider.notifier).removeById(id);
  }

  /// Marks all notices as read (`POST /notices/read-all`) and syncs state.
  Future<int> markAllAsRead() async {
    final updated = await ref.read(noticeRepositoryProvider).markAllAsRead();

    final currentFeed = state.asData?.value;
    if (currentFeed != null) {
      state = AsyncValue.data(
        NoticesFeed(
          serverTime: currentFeed.serverTime,
          notices: [
            for (final notice in currentFeed.notices)
              notice.copyWith(isRead: true),
          ],
        ),
      );
    }

    ref.read(unreadNoticesProvider.notifier).clearAll();
    return updated;
  }
}

/// Primary Riverpod provider for reading all notices and triggering mutations.
final noticesProvider = AsyncNotifierProvider<NoticesNotifier, NoticesFeed>(
  NoticesNotifier.new,
  name: 'noticesProvider',
  retry: (_, _) => null,
);

/// Manages unread notices (`GET /notices?filter=unread`) for the Unread tab.
class UnreadNoticesNotifier extends AsyncNotifier<NoticesFeed> {
  @override
  Future<NoticesFeed> build() {
    return ref.watch(noticeRepositoryProvider).fetchNotices(unreadOnly: true);
  }

  /// Re-fetches `GET /notices?filter=unread`.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(noticeRepositoryProvider).fetchNotices(unreadOnly: true),
    );
  }

  /// Removes a single notice locally after `POST /notices/{id}/read`.
  void removeById(String id) {
    final currentFeed = state.asData?.value;
    if (currentFeed == null) return;
    state = AsyncValue.data(
      NoticesFeed(
        serverTime: currentFeed.serverTime,
        notices: currentFeed.notices.where((n) => n.id != id).toList(),
      ),
    );
  }

  /// Clears unread notices locally after `POST /notices/read-all`.
  void clearAll() {
    final currentFeed = state.asData?.value;
    if (currentFeed == null) return;
    state = AsyncValue.data(
      NoticesFeed(serverTime: currentFeed.serverTime, notices: const []),
    );
  }
}

/// Riverpod provider for the `Unread` tab (`GET /notices?filter=unread`).
final unreadNoticesProvider =
    AsyncNotifierProvider<UnreadNoticesNotifier, NoticesFeed>(
      UnreadNoticesNotifier.new,
      name: 'unreadNoticesProvider',
      retry: (_, _) => null,
    );
