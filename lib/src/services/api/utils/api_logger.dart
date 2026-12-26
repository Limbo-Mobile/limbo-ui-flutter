import 'dart:collection';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Diagnostic log of API traffic.
///
/// Only the method, the route template, the status and the kind of failure are
/// recorded. Bodies, headers, query strings, ids and server messages never
/// reach the buffer or the console: they carry passwords, tokens and personal
/// data. Disabled outside debug builds.
class ApiLogger {
  static final Queue<String> _logBuffer = Queue();
  static const int _maxBufferSize = 100;

  /// Turns the capture on or off. Off by default in profile and release.
  static bool enabled = kDebugMode;

  static void _add(String entry) {
    if (_logBuffer.length >= _maxBufferSize) {
      _logBuffer.removeFirst();
    }
    _logBuffer.addLast(entry);
    debugPrint(entry);
  }

  static void logRequest(RequestOptions options) {
    if (!enabled) return;
    _add('API → ${options.method} ${_route(options)}');
  }

  static void logResponse(Response response) {
    if (!enabled) return;
    final request = response.requestOptions;
    _add('API ← ${response.statusCode} ${request.method} ${_route(request)}');
  }

  static void logError(DioException error) {
    if (!enabled) return;
    final request = error.requestOptions;
    _add(
      'API ✗ ${error.response?.statusCode ?? error.type.name} '
      '${request.method} ${_route(request)}',
    );
  }

  static void logException(Object error, StackTrace? stack, {String? context}) {
    if (!enabled) return;
    _add('API ✗ ${error.runtimeType} (${context ?? 'unknown'})');
  }

  static List<String> getLogs() => _logBuffer.toList();

  static void clearLogs() => _logBuffer.clear();

  /// Path without host or query, with ids replaced by `{id}`.
  static String _route(RequestOptions options) => options.uri.pathSegments
      .map((s) => RegExp(r'\d').hasMatch(s) && s != 'v1' ? '{id}' : s)
      .join('/');
}
