import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

/// Dio [HttpClientAdapter] that simulates the Notice Board REST API in memory
/// using `assets/data/notices.json` and a ~500ms response delay.
class MockNoticeDioAdapter implements HttpClientAdapter {
  MockNoticeDioAdapter(
    this._bundle,
    this._now,
    this._hasInternet, {
    this.responseDelay = const Duration(milliseconds: 500),
  });

  static const String _noticesAssetPath = 'assets/data/notices.json';

  final AssetBundle _bundle;
  final DateTime Function() _now;
  final Future<bool> Function() _hasInternet;
  final Duration responseDelay;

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
      final filter = options.queryParameters['filter'];
      final notices = _cachedNotices!;
      final filtered = filter == 'unread'
          ? notices.where((item) => item['is_read'] == false).toList()
          : notices;

      return _jsonResponse(200, {
        'server_time': _now().toUtc().toIso8601String(),
        'notices': filtered.map((item) => Map<String, dynamic>.from(item)).toList(),
      });
    }

    if (method == 'POST' && path == '/notices/read-all') {
      var updated = 0;
      for (final item in _cachedNotices!) {
        if (item['is_read'] == false) {
          item['is_read'] = true;
          updated++;
        }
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

    _cachedNotices = rawNotices
        .whereType<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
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
