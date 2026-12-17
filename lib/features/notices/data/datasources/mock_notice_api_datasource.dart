import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';

/// Notice API client powered by [Dio].
class MockNoticeApiDataSource {
  const MockNoticeApiDataSource(this._dio);

  final Dio _dio;

  /// `GET /notices` or `GET /notices?filter=unread` -> `{ server_time, notices }`.
  Future<Map<String, dynamic>> getNotices({String? filter}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: {'filter': ?filter},
      );
      return _requireBody(response);
    } on DioException catch (error) {
      throw _mapDioException(error, 'Failed to fetch notices.');
    } catch (error) {
      throw AppException('Failed to fetch notices.', cause: error);
    }
  }

  /// `POST /notices/{id}/read` -> `{ id, is_read: true }`.
  Future<Map<String, dynamic>> markAsRead(String id) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/$id/read',
      );
      return _requireBody(response);
    } on DioException catch (error) {
      throw _mapDioException(error, 'Failed to mark notice as read.');
    } catch (error) {
      throw AppException('Failed to mark notice as read.', cause: error);
    }
  }

  /// `POST /notices/read-all` -> `{ updated: <count> }`.
  Future<Map<String, dynamic>> markAllAsRead() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );
      return _requireBody(response);
    } on DioException catch (error) {
      throw _mapDioException(error, 'Failed to mark all notices as read.');
    } catch (error) {
      throw AppException('Failed to mark all notices as read.', cause: error);
    }
  }

  Map<String, dynamic> _requireBody(Response<Map<String, dynamic>> response) {
    final data = response.data;
    if (data == null) {
      throw const AppException('Empty response from notices API.');
    }
    return data;
  }

  AppException _mapDioException(DioException error, String fallbackMessage) {
    if (error.type == DioExceptionType.connectionError) {
      return const AppException(
        'No internet connection. Please check your connection and try again.',
      );
    }
    return AppException(fallbackMessage, cause: error);
  }
}
