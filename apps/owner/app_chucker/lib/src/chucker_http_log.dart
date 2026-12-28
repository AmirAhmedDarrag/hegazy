import 'dart:convert';

/// One HTTP round-trip captured for the current app session.
class ChuckerHttpLog {
  ChuckerHttpLog({
    required this.id,
    required this.method,
    required this.uri,
    required this.startedAt,
  });

  final int id;
  final String method;
  final String uri;
  final DateTime startedAt;

  bool loading = true;
  int? statusCode;
  String? statusMessage;
  String? errorSummary;
  Map<String, List<String>>? requestHeaders;
  String? requestBody;
  Map<String, List<String>>? responseHeaders;
  String? responseBody;
  int? durationMs;

  String get oneLine => loading
      ? '$method ${Uri.parse(uri).path} …'
      : '$method ${Uri.parse(uri).path} → ${statusCode ?? '—'}';

  String buildShareText() {
    final buf = StringBuffer()
      ..writeln('${method.toUpperCase()} $uri')
      ..writeln('Started: $startedAt');
    if (!loading) {
      buf.writeln('Status: ${statusCode ?? '—'} ${statusMessage ?? ''}');
      if (durationMs != null) buf.writeln('Duration: ${durationMs}ms');
      if (errorSummary != null) buf.writeln('Error: $errorSummary');
    }
    if (requestHeaders != null && requestHeaders!.isNotEmpty) {
      buf.writeln('\n--- Request headers ---');
      requestHeaders!.forEach((k, v) => buf.writeln('$k: ${v.join(', ')}'));
    }
    if (requestBody != null && requestBody!.isNotEmpty) {
      buf.writeln('\n--- Request body ---');
      buf.writeln(_prettyJsonOrRaw(requestBody!));
    }
    if (responseHeaders != null && responseHeaders!.isNotEmpty) {
      buf.writeln('\n--- Response headers ---');
      responseHeaders!.forEach((k, v) => buf.writeln('$k: ${v.join(', ')}'));
    }
    if (responseBody != null && responseBody!.isNotEmpty) {
      buf.writeln('\n--- Response body ---');
      buf.writeln(_prettyJsonOrRaw(responseBody!));
    }
    return buf.toString();
  }

  static String _prettyJsonOrRaw(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return raw;
    final first = t.codeUnitAt(0);
    if (first != 0x7B && first != 0x5B) return raw;
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(t));
    } catch (_) {
      return raw;
    }
  }
}
