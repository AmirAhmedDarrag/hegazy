import 'dart:convert';

import 'package:dio/dio.dart';

abstract final class _Ansi {
  static const reset = '\x1B[0m';
  static const orange = '\x1B[38;2;255;149;0m';
  static const green = '\x1B[38;2;80;220;140m';
  static const red = '\x1B[38;2;235;75;85m';
  static const amber = '\x1B[38;2;255;193;7m';
  static const dim = '\x1B[38;5;245m';
}

/// Framed, colorized Dio logs for terminal debugging.
class AppDioLoggingInterceptor extends Interceptor {
  AppDioLoggingInterceptor({
    this.innerWidth = 72,
    this.logRequestHeaders = true,
    this.logResponseHeaders = true,
    void Function(String line)? log,
  }) : _log = log ?? _defaultLog;

  final int innerWidth;
  final bool logRequestHeaders;
  final bool logResponseHeaders;
  final void Function(String line) _log;

  static const JsonEncoder _pretty = JsonEncoder.withIndent('  ');

  static void _defaultLog(String line) {
    // ignore: avoid_print
    print(line);
  }

  int get _w => innerWidth;

  String _padVisible(String text) {
    if (text.length <= _w) return text.padRight(_w);
    return text.substring(0, _w);
  }

  Iterable<String> _wrap(String line) sync* {
    if (line.isEmpty) {
      yield '';
      return;
    }
    var rest = line;
    while (rest.isNotEmpty) {
      if (rest.length <= _w) {
        yield rest;
        return;
      }
      var cut = rest.lastIndexOf(' ', _w);
      if (cut <= 0) cut = _w;
      yield rest.substring(0, cut).trimRight();
      rest = rest.substring(cut).trimLeft();
    }
  }

  void _emitFrame({
    required String color,
    required String title,
    required List<String> lines,
  }) {
    final h = '═' * (_w + 2);
    _log('$color╔$h╗${_Ansi.reset}');
    for (final t in _wrap('▶ $title')) {
      _log('$color║ ${_padVisible(t)} ║${_Ansi.reset}');
    }
    _log('$color╠$h╣${_Ansi.reset}');
    for (final raw in lines) {
      for (final part in _wrap(raw)) {
        _log('$color║ ${_padVisible(part)} ║${_Ansi.reset}');
      }
    }
    _log('$color╚$h╝${_Ansi.reset}');
  }

  List<String> _linesForRequest(RequestOptions o) {
    final out = <String>[
      '${o.method} ${o.uri}',
      '${_Ansi.dim}── ${_Ansi.reset}responseType: ${o.responseType}',
      '${_Ansi.dim}── ${_Ansi.reset}connectTimeout: ${o.connectTimeout}',
    ];
    if (logRequestHeaders && o.headers.isNotEmpty) {
      out.add('');
      out.add('Headers:');
      o.headers.forEach((k, v) {
        out.add('  $k: $v');
      });
    }
    out.add('');
    out.add('Body:');
    out.addAll(_stringifyData(o.data).split('\n'));
    return out;
  }

  List<String> _linesForResponse(Response<dynamic> r) {
    final out = <String>[
      'HTTP ${r.statusCode} ${r.statusMessage ?? ''}'.trim(),
      '${_Ansi.dim}── ${_Ansi.reset}${r.realUri}',
    ];
    if (logResponseHeaders && r.headers.map.isNotEmpty) {
      out.add('');
      out.add('Headers:');
      r.headers.forEach((k, values) {
        out.add('  $k: ${values.join(', ')}');
      });
    }
    out.add('');
    out.add('Body:');
    out.addAll(_stringifyData(r.data).split('\n'));
    return out;
  }

  List<String> _linesForError(DioException e) {
    final out = <String>['${e.type.name}  ${e.message ?? ''}'.trim()];
    final r = e.response;
    if (r != null) {
      out.add('HTTP ${r.statusCode} ${r.statusMessage ?? ''}'.trim());
      out.add('${r.realUri}');
      out.add('');
      out.add('Body:');
      out.addAll(_stringifyData(r.data).split('\n'));
    }
    return out;
  }

  String _stringifyData(dynamic data) {
    if (data == null) return 'null';
    if (data is String) return data;
    if (data is Map) {
      try {
        return _pretty.convert(data);
      } catch (_) {
        return data.toString();
      }
    }
    if (data is List) {
      try {
        return _pretty.convert(data);
      } catch (_) {
        return data.toString();
      }
    }
    if (data is FormData) {
      final buf = StringBuffer();
      if (data.fields.isNotEmpty) {
        buf.writeln('fields:');
        for (final e in data.fields) {
          buf.writeln('  ${e.key}: ${e.value}');
        }
      }
      if (data.files.isNotEmpty) {
        buf.writeln('files:');
        for (final e in data.files) {
          buf.writeln(
            '  ${e.key}: ${e.value.filename ?? e.value.length} bytes',
          );
        }
      }
      return buf.toString().trimRight();
    }
    return data.toString();
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _emitFrame(
      color: _Ansi.orange,
      title: 'DIO REQUEST',
      lines: _linesForRequest(options),
    );
    _log('');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final code = response.statusCode ?? 0;
    final (String color, String title) = switch (code) {
      >= 200 && < 300 => (_Ansi.green, 'DIO RESPONSE (2xx success)'),
      >= 300 && < 400 => (_Ansi.amber, 'DIO RESPONSE (3xx redirect)'),
      _ => (_Ansi.red, 'DIO RESPONSE (4xx/5xx error)'),
    };
    _emitFrame(color: color, title: title, lines: _linesForResponse(response));
    _log('');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _emitFrame(
      color: _Ansi.red,
      title: 'DIO ERROR (failure)',
      lines: _linesForError(err),
    );
    _log('');
    handler.next(err);
  }
}
