import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dio [HttpClientAdapter] that simulates the Notice Board REST API in memory
/// using `assets/data/notices.json`, persists `is_read` flags in local storage,
/// and applies a ~500ms response delay.
class MockNoticeDioAdapter implements HttpClientAdapter {
  MockNoticeDioAdapter(
    this._bundle,
    this._now,
    this._hasInternet, {
    this.responseDelay = const Duration(milliseconds: 500),
    Future<SharedPreferences> Function()? prefsLoader,
  }) : _prefsLoader = prefsLoader ?? SharedPreferences.getInstance;

  static const String _noticesAssetPath = 'assets/data/notices.json';
  static const String _readNoticeIdsKey = 'read_notice_ids';

  final AssetBundle _bundle;
  final DateTime Function() _now;
  final Future<bool> Function() _hasInternet;
  final Duration responseDelay;
  final Future<SharedPreferences> Function() _prefsLoader;

  List<Map<String, dynamic>>? _cachedNotices;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final connected = await _hasInternet();
    if (!connected) {
      throw DioException.connectionError(
        requestOptions: options,
        reason:
            'No internet connection. Please check your connection and try again.',
      );
    }

    if (responseDelay > Duration.zero) {
      await Future<void>.delayed(responseDelay);
    }

    await _ensureLoaded();

    final method = options.method.toUpperCase();
    final path = options.path;

    if (method == 'GET' && path == '/notices') {
      debugPrint('========== GET /notices START ==========');

      // 1. Check incoming query parameters
      final filter = options.queryParameters['filter'];

      debugPrint('Request Method: $method');
      debugPrint('Request Path: $path');
      debugPrint('Query Parameters: ${options.queryParameters}');
      debugPrint('Filter Value: $filter');

      // 2. Check cached data
      final notices = _cachedNotices!;

      debugPrint('Total Cached Notices: ${notices.length}');
      debugPrint('Cached Notices: $notices');

      // 3. Apply filter
      final filtered = filter == 'unread'
          ? notices.where((item) => item['is_read'] == false).toList()
          : notices;

      debugPrint('Filtered Notices Count: ${filtered.length}');
      debugPrint('Filtered Notices: $filtered');

      // 4. Prepare response
      final responseData = {
        'server_time': _now().toUtc().toIso8601String(),
        'notices': filtered
            .map((item) => Map<String, dynamic>.from(item))
            .toList(),
      };

      debugPrint('Final API Response: $responseData');
      debugPrint('========== GET /notices END ==========');

      return _jsonResponse(200, responseData);
    }

    if (method == 'POST' && path == '/notices/read-all') {
      var updated = 0;
      for (final item in _cachedNotices!) {
        if (item['is_read'] == false) {
          item['is_read'] = true;
          updated++;
        }
      }
      if (updated > 0) {
        await _persistReadIds();
      }
      return _jsonResponse(200, {'updated': updated});
    }

    final readMatch = RegExp(r'^/notices/([^/]+)/read$').firstMatch(path);
    if (method == 'POST' && readMatch != null) {
      final id = readMatch.group(1)!;
      final index = _cachedNotices!.indexWhere((item) => item['id'] == id);
      if (index == -1) {
        return _jsonResponse(404, {'error': 'Notice not found.'});
      }
      _cachedNotices![index]['is_read'] = true;
      await _persistReadIds();
      return _jsonResponse(200, {'id': id, 'is_read': true});
    }

    return _jsonResponse(404, {'error': 'Endpoint not found: $method $path'});
  }

  Future<void> _ensureLoaded() async {
    if (_cachedNotices != null) return;

    final rawJson = await _bundle.loadString(_noticesAssetPath, cache: false);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid notices payload format.');
    }

    final rawNotices = decoded['notices'];
    if (rawNotices is! List<dynamic>) {
      throw const FormatException('Missing notices list in payload.');
    }

    final prefs = await _prefsLoader();
    final persistedReadIds =
        (prefs.getStringList(_readNoticeIdsKey) ?? const <String>[]).toSet();

    _cachedNotices = rawNotices.whereType<Map<String, dynamic>>().map((item) {
      final notice = Map<String, dynamic>.from(item);
      if (persistedReadIds.contains(notice['id'])) {
        notice['is_read'] = true;
      }
      return notice;
    }).toList();
  }

  Future<void> _persistReadIds() async {
    final prefs = await _prefsLoader();
    final readIds = _cachedNotices!
        .where((item) => item['is_read'] == true)
        .map((item) => item['id'])
        .whereType<String>()
        .toList();
    await prefs.setStringList(_readNoticeIdsKey, readIds);
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
