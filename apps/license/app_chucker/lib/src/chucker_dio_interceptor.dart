import 'dart:convert';

import 'package:dio/dio.dart';

import 'chucker_http_log.dart';
import 'chucker_store.dart';

/// [RequestOptions.extra] key storing the Chucker log id.
const String kAppChuckerRequestId = 'app_chucker_req_id';

class ChuckerDioInterceptor extends Interceptor {
  ChuckerDioInterceptor(this._store);

  final ChuckerStore _store;

  int _seq = 0;

  Map<String, List<String>> _headersMap(Headers h) {
    final m = <String, List<String>>{};
    h.forEach((name, values) {
      m[name] = List<String>.from(values);
    });
    return m;
  }

  Map<String, List<String>> _headersFromOptions(Map<String, dynamic> raw) {
    final m = <String, List<String>>{};
    raw.forEach((k, v) {
      if (v == null) return;
      if (v is List) {
        m[k] = v.map((e) => e.toString()).toList();
      } else {
        m[k] = [v.toString()];
      }
    });
    return m;
  }

  String? _bodyPreview(dynamic data) {
    if (data == null) return null;
    if (data is FormData) {
      final fields = data.fields.map((e) => '${e.key}=${e.value}').join(', ');
      return '[FormData] $fields · ${data.files.length} file(s)';
    }
    try {
      if (data is List<int>) {
        return '[binary ${data.length} bytes]';
      }
      final s = data is String ? data : jsonEncode(data);
      if (s.length > 48000) {
        return '${s.substring(0, 48000)}…';
      }
      return s;
    } catch (_) {
      return data.toString();
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final id = ++_seq;
    options.extra[kAppChuckerRequestId] = id;

    final log = ChuckerHttpLog(
      id: id,
      method: options.method,
      uri: options.uri.toString(),
      startedAt: DateTime.now(),
    );
    log.requestHeaders = _headersFromOptions(options.headers);
    log.requestBody = _bodyPreview(options.data);
    _store.add(log);

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _finish(response.requestOptions, response: response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _finish(err.requestOptions, error: err);
    handler.next(err);
  }

  void _finish(
    RequestOptions options, {
    Response<dynamic>? response,
    DioException? error,
  }) {
    final id = options.extra[kAppChuckerRequestId] as int?;
    if (id == null) return;

    final log = _store.byId(id);
    if (log == null) return;

    log.loading = false;
    log.durationMs = DateTime.now().difference(log.startedAt).inMilliseconds;

    if (response != null) {
      log.statusCode = response.statusCode;
      log.statusMessage = response.statusMessage;
      log.responseHeaders = _headersMap(response.headers);
      log.responseBody = _bodyPreview(response.data);
    } else if (error != null) {
      log.errorSummary = error.message ?? error.toString();
      final res = error.response;
      log.statusCode = res?.statusCode;
      log.statusMessage = res?.statusMessage;
      if (res != null) {
        log.responseHeaders = _headersMap(res.headers);
        log.responseBody = _bodyPreview(res.data);
      }
    }

    _store.touch(id);
  }
}
