import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_constants.dart';
import '../error/exceptions.dart';
import '../storage/token_storage.dart';
import 'logging_interceptor.dart';

class ApiClient {
  ApiClient(this._tokens) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.read();
          if (token != null) {
            options.headers[ApiConstants.authorizationHeader] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
    // Added after the token interceptor so the log shows the final headers.
    if (kDebugMode) _dio.interceptors.add(LoggingInterceptor());
  }

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {ApiConstants.deviceIdHeader: ApiConstants.deviceId},
    ),
  );

  final TokenStorage _tokens;

  /// Called with the printJobs of any answer that has them.
  void Function(List<dynamic> jobs)? onPrintJobs;

  /// Called with the branch's printers whenever the setup is loaded.
  void Function(List<dynamic> printers)? onPrinters;

  Future<dynamic> post(
      String path, {
        Object? body,
        Map<String, String>? headers,
      }) =>
      _send(() => _dio.post(path, data: body, options: Options(headers: headers)));

  Future<dynamic> put(String path, {Object? body}) =>
      _send(() => _dio.put(path, data: body));

  Future<dynamic> patch(String path, {Object? body}) =>
      _send(() => _dio.patch(path, data: body));

  Future<dynamic> delete(String path, {Object? body}) =>
      _send(() => _dio.delete(path, data: body));

  /// A file, such as a receipt PDF. [path] is from the server's root.
  Future<Uint8List> bytes(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final res = await _dio.get<List<int>>(
        Uri.parse(ApiConstants.baseUrl).resolve(path).toString(),
        queryParameters: queryParameters,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(res.data!);
    } on DioException catch (e) {
      throw ApiException(e.message ?? 'Network error');
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _send(() => _dio.get(path, queryParameters: queryParameters));

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final res = await request();
      // Success is {success, data: {message, data}}; login is directly in data.
      final body = res.data;
      final data = body is Map ? body['data'] : body;
      final result = data is Map && data.containsKey('data') ? data['data'] : data;
      final jobs = result is Map ? result['printJobs'] : null;
      if (jobs is List && jobs.isNotEmpty) onPrintJobs?.call(jobs);
      final printers = result is Map ? result['printers'] : null;
      if (printers is List) onPrinters?.call(printers);
      return result;
    } on DioException catch (e) {
      final data = e.response?.data;
      final error = data is Map ? data['error'] : null;
      final details = error is Map ? error['details'] : null;
      throw ApiException(
        (error is Map ? error['message']?.toString() : null) ??
            e.message ??
            'Network error',
        reason: details is Map ? details['reason']?.toString() : null,
      );
    }
  }
}
