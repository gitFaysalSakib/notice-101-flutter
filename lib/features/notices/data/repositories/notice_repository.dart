import '../datasources/mock_notice_api_datasource.dart';
import '../models/notice_model.dart';

/// Repository responsible for fetching and updating notices via the API.
class NoticeRepository {
  const NoticeRepository(this._dataSource);

  final MockNoticeApiDataSource _dataSource;

  /// Fetches notices (`GET /notices` or `GET /notices?filter=unread`).
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dataSource.getNotices(
      filter: unreadOnly ? 'unread' : null,
    );
    final serverTime = DateTime.parse(response['server_time'] as String);
    final rawNotices = response['notices'] as List<dynamic>;
    final notices = rawNotices
        .whereType<Map<String, dynamic>>()
        .map(Notice.fromJson)
        .toList();

    return NoticesFeed(serverTime: serverTime, notices: notices);
  }

  /// Marks a single notice as read (`POST /notices/{id}/read`).
  Future<void> markAsRead(String id) async {
    await _dataSource.markAsRead(id);
  }

  /// Marks all notices as read (`POST /notices/read-all`).
  Future<int> markAllAsRead() async {
    final response = await _dataSource.markAllAsRead();
    return response['updated'] as int? ?? 0;
  }
}
