import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_board/app.dart';
import 'package:notice_board/core/providers/core_providers.dart';
import 'package:notice_board/features/notices/data/models/notice_model.dart';
import 'package:notice_board/features/notices/data/repositories/notice_repository.dart';
import 'package:notice_board/features/notices/domain/entities/notice_tab.dart';
import 'package:notice_board/features/notices/presentation/providers/notices_provider.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_skeleton_list.dart';
import 'package:notice_board/features/notices/presentation/widgets/notices_empty_state.dart';
import 'package:notice_board/features/notices/presentation/widgets/notices_error_state.dart';

class _StubNoticeRepository implements NoticeRepository {
  _StubNoticeRepository(this._notices);

  final List<Notice> _notices;
  int fetchCount = 0;

  @override
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false}) async {
    fetchCount++;
    final items = unreadOnly
        ? _notices.where((notice) => !notice.isRead).toList()
        : _notices;
    return NoticesFeed(
      serverTime: DateTime.utc(2026, 1, 1),
      notices: items,
    );
  }

  @override
  Future<void> markAsRead(String id) async {}

  @override
  Future<int> markAllAsRead() async => 0;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Shows skeleton for ~500ms, loads Dio mock API, and supports mark-read & mark-all-read',
    (WidgetTester tester) async {
      final container = ProviderContainer(
        overrides: [
          connectivityCheckProvider.overrideWithValue(() async => true),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const NoticeBoardApp(),
        ),
      );

      // Immediately and at 300ms, skeleton loading is visible.
      expect(find.byType(NoticesSkeletonList), findsOneWidget);
      expect(find.byType(NoticeCardSkeleton), findsWidgets);
      expect(find.byType(NoticeCard), findsNothing);

      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(NoticesSkeletonList), findsOneWidget);
      expect(find.byType(NoticeCard), findsNothing);

      // Advance past the 500ms Dio mock adapter delay.
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.byType(NoticesSkeletonList), findsNothing);
      final feed = container.read(noticesProvider).requireValue;
      expect(feed.notices.length, 12);
      expect(feed.serverTime.isUtc, isTrue);

      for (final tab in NoticeTab.values) {
        expect(find.widgetWithText(Tab, tab.label), findsOneWidget);
      }

      // All tab renders notices from assets/data/notices.json.
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('Holiday notice'), findsOneWidget);

      // Unread tab calls GET /notices?filter=unread and shows unread notices only.
      await tester.tap(find.widgetWithText(Tab, NoticeTab.unread.label));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      expect(
        container.read(noticesProvider).hasValue,
        isTrue,
        reason: 'noticesProvider state: ${container.read(noticesProvider)}',
      );
      await tester.pumpAndSettle();
      expect(find.text('Holiday notice'), findsNothing);
      expect(find.text('Class rescheduled'), findsOneWidget);

      // Tapping an unread notice calls POST /notices/{id}/read and removes it from Unread.
      await tester.tap(find.text('Class rescheduled'));
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      expect(
        container.read(noticesProvider).hasValue,
        isTrue,
        reason: 'noticesProvider state: ${container.read(noticesProvider)}',
      );
      await tester.pumpAndSettle();
      expect(find.text('Class rescheduled'), findsNothing);

      // Exams tab shows exam notices only.
      await tester.tap(find.widgetWithText(Tab, NoticeTab.exams.label));
      await tester.pumpAndSettle();
      expect(find.text('Exam reminder'), findsOneWidget);

      // Classes tab shows class notices only.
      await tester.tap(find.widgetWithText(Tab, NoticeTab.classes.label));
      await tester.pumpAndSettle();
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('Exam reminder'), findsNothing);

      // Mark all read calls POST /notices/read-all and clears Unread tab.
      await tester.tap(find.byTooltip('Mark all read'));
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      expect(
        container.read(noticesProvider).hasValue,
        isTrue,
        reason: 'noticesProvider state: ${container.read(noticesProvider)}',
      );
      await tester.pumpAndSettle();
      expect(find.text('Marked 5 notices as read'), findsOneWidget);

      await tester.tap(find.widgetWithText(Tab, NoticeTab.unread.label));
      await tester.pumpAndSettle();
      expect(find.byType(NoticesEmptyState), findsOneWidget);
      expect(find.text('No unread notices'), findsOneWidget);
    },
  );

  testWidgets(
    'Shows empty-state UI across all tabs when notices list is empty and refreshes on tap',
    (WidgetTester tester) async {
      final stubRepo = _StubNoticeRepository(const []);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            noticeRepositoryProvider.overrideWithValue(stubRepo),
          ],
          child: const NoticeBoardApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(stubRepo.fetchCount, 2);
      expect(find.byType(NoticeCard), findsNothing);
      expect(find.byType(NoticesEmptyState), findsOneWidget);
      expect(find.text('No notices yet'), findsOneWidget);

      await tester.tap(find.widgetWithText(Tab, NoticeTab.unread.label));
      await tester.pumpAndSettle();
      expect(find.byType(NoticesEmptyState), findsOneWidget);
      expect(find.text('No unread notices'), findsOneWidget);

      await tester.tap(find.widgetWithText(Tab, NoticeTab.exams.label));
      await tester.pumpAndSettle();
      expect(find.byType(NoticesEmptyState), findsOneWidget);
      expect(find.text('No exam notices'), findsOneWidget);

      await tester.tap(find.widgetWithText(Tab, NoticeTab.classes.label));
      await tester.pumpAndSettle();
      expect(find.byType(NoticesEmptyState), findsOneWidget);
      expect(find.text('No class notices'), findsOneWidget);

      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();
      expect(stubRepo.fetchCount, 3);
    },
  );

  testWidgets(
    'Shows error state when offline and loads notices on Retry after reconnecting',
    (WidgetTester tester) async {
      var isOnline = false;
      final container = ProviderContainer(
        overrides: [
          connectivityCheckProvider.overrideWithValue(() async => isOnline),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const NoticeBoardApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NoticesErrorState), findsOneWidget);
      expect(find.text('Unable to load notices'), findsOneWidget);
      expect(
        find.text(
          'No internet connection. Please check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);

      // Reconnect and tap Retry.
      isOnline = true;
      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(find.byType(NoticesSkeletonList), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      expect(
        container.read(noticesProvider).hasValue,
        isTrue,
        reason: 'noticesProvider state: ${container.read(noticesProvider)}',
      );
      await tester.pumpAndSettle();

      expect(find.byType(NoticesSkeletonList), findsNothing);

      expect(find.byType(NoticesSkeletonList), findsNothing);
      expect(find.byType(NoticesErrorState), findsNothing);
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('Holiday notice'), findsOneWidget);
    },
  );

  testWidgets(
    'Persists read flag in local storage across app restarts',
    (WidgetTester tester) async {
      // First app session: load notices and mark "Class rescheduled" (n_001) as read.
      final firstContainer = ProviderContainer(
        overrides: [
          connectivityCheckProvider.overrideWithValue(() async => true),
        ],
      );
      addTearDown(firstContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: firstContainer,
          child: const NoticeBoardApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Class rescheduled'));
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        firstContainer
            .read(noticesProvider)
            .requireValue
            .notices
            .firstWhere((n) => n.id == 'n_001')
            .isRead,
        isTrue,
      );

      // Simulate full app restart with a brand-new ProviderContainer & adapter.
      final restartedContainer = ProviderContainer(
        overrides: [
          connectivityCheckProvider.overrideWithValue(() async => true),
        ],
      );
      addTearDown(restartedContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: const ValueKey('restarted-app'),
          container: restartedContainer,
          child: const NoticeBoardApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      await tester.pumpAndSettle();

      // Notice n_001 remains marked as read after restart and is excluded from Unread.
      expect(
        restartedContainer
            .read(noticesProvider)
            .requireValue
            .notices
            .firstWhere((n) => n.id == 'n_001')
            .isRead,
        isTrue,
      );

      await tester.tap(find.widgetWithText(Tab, NoticeTab.unread.label));
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Class rescheduled'), findsNothing);
      expect(find.text('Exam reminder'), findsOneWidget);
    },
  );
}
