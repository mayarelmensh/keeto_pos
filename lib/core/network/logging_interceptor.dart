import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Prints to the Run console in debug builds only, because it shows
/// passwords and tokens. Search the console for "[KEETO]".
void apiLog(String message) {
  if (!kDebugMode) return;
  for (final line in message.split('\n')) {
    // Android cuts long lines, so they are printed in pieces.
    for (var i = 0; i < line.length; i += 800) {
      final end = i + 800 < line.length ? i + 800 : line.length;
      debugPrint('[KEETO] ${line.substring(i, end)}');
    }
  }
}

/// Prints every request, response and error.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    apiLog('REQUEST ${options.method} ${options.uri}\n'
        'Headers: ${_format(options.headers)}\n'
        'Body: ${_format(options.data)}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final request = response.requestOptions;
    apiLog('RESPONSE ${response.statusCode} ${request.method} ${request.uri}\n'
        'Body: ${_format(response.data)}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final request = err.requestOptions;
    apiLog('ERROR ${err.response?.statusCode ?? err.type.name} ${request.method} ${request.uri}\n'
        'Message: ${err.message}\n'
        'Body: ${_format(err.response?.data)}');
    handler.next(err);
  }

  String _format(Object? value) {
    if (value == null) return '-';
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      return value.toString();
    }
  }
}