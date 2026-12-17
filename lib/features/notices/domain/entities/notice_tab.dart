import '../../data/models/notice_model.dart';

/// Filter tabs displayed on the notice board UI.
enum NoticeTab {
  all('All'),
  unread('Unread'),
  exams('Exams'),
  classes('Classes');

  const NoticeTab(this.label);

  /// Human-readable label shown in the tab bar.
  final String label;

  /// Returns `true` when [notice] should appear under this tab.
  bool matches(Notice notice) {
    return switch (this) {
      NoticeTab.all => true,
      NoticeTab.unread => !notice.isRead,
      NoticeTab.exams => notice.category == NoticeCategory.exams,
      NoticeTab.classes => notice.category == NoticeCategory.classes,
    };
  }
}
