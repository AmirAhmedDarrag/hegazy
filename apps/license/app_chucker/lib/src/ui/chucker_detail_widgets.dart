import 'dart:convert';

import 'package:flutter/material.dart';

import '../chucker_http_log.dart';

/// Shared pretty-print / display text for request & response bodies.
class ChuckerBodyFormatter {
  ChuckerBodyFormatter._();

  static String? tryPrettyJson(String input) {
    final t = input.trim();
    if (t.isEmpty) return null;
    final first = t.codeUnitAt(0);
    if (first != 0x7B && first != 0x5B) return null;
    try {
      final decoded = jsonDecode(t);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
      return null;
    }
  }

  static String displayText(String raw) => tryPrettyJson(raw) ?? raw;

  static bool isFormattedJson(String raw) => tryPrettyJson(raw) != null;
}

/// Builds [TextSpan]s with [query] matches highlighted (case-insensitive).
List<TextSpan> chuckerHighlightSpans({
  required String text,
  required String query,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  final q = query.trim();
  if (q.isEmpty) {
    return [TextSpan(text: text, style: baseStyle)];
  }
  final pattern = RegExp(RegExp.escape(q), caseSensitive: false);
  final spans = <TextSpan>[];
  var start = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > start) {
      spans.add(
        TextSpan(text: text.substring(start, m.start), style: baseStyle),
      );
    }
    spans.add(
      TextSpan(text: text.substring(m.start, m.end), style: highlightStyle),
    );
    start = m.end;
  }
  if (start < text.length) {
    spans.add(TextSpan(text: text.substring(start), style: baseStyle));
  }
  return spans;
}

int chuckerMatchCount(String text, String query) {
  final q = query.trim();
  if (q.isEmpty) return 0;
  final pattern = RegExp(RegExp.escape(q), caseSensitive: false);
  return pattern.allMatches(text).length;
}

/// Overview: method, URL, timing, status — row-based (not a raw text block).
class ChuckerOverviewCard extends StatelessWidget {
  const ChuckerOverviewCard({super.key, required this.log});

  final ChuckerHttpLog log;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            _overviewRow(context, 'Method', log.method.toUpperCase(), scheme),
            _overviewRow(
              context,
              'URL',
              log.uri,
              scheme,
              valueSelectable: true,
            ),
            _overviewRow(
              context,
              'Started',
              log.startedAt.toIso8601String(),
              scheme,
            ),
            if (!log.loading)
              _overviewRow(
                context,
                'Status',
                '${log.statusCode ?? '—'} ${log.statusMessage ?? ''}'.trim(),
                scheme,
              ),
            if (log.durationMs != null)
              _overviewRow(context, 'Duration', '${log.durationMs} ms', scheme),
            if (log.errorSummary != null && log.errorSummary!.isNotEmpty)
              _overviewRow(
                context,
                'Error',
                log.errorSummary!,
                scheme,
                valueColor: scheme.error,
              ),
          ],
        ),
      ),
    );
  }

  static Widget _overviewRow(
    BuildContext context,
    String label,
    String value,
    ColorScheme scheme, {
    bool valueSelectable = false,
    Color? valueColor,
  }) {
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    final valueStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: valueColor ?? scheme.onSurface);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 88, child: Text(label, style: labelStyle)),
          Expanded(
            child: valueSelectable
                ? SelectableText(value, style: valueStyle)
                : Text(value, style: valueStyle),
          ),
        ],
      ),
    );
  }
}

/// Headers as a structured table (name / value columns).
class ChuckerHeadersTable extends StatelessWidget {
  const ChuckerHeadersTable({super.key, required this.headers});

  final Map<String, List<String>> headers;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final border = BorderSide(
      color: scheme.outlineVariant.withValues(alpha: 0.5),
    );
    final entries = headers.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(0.38),
          1: FlexColumnWidth(0.62),
        },
        border: TableBorder(
          horizontalInside: border,
          top: border,
          bottom: border,
          left: border,
          right: border,
          verticalInside: border,
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(color: scheme.surfaceContainerHighest),
            children: [
              _headerCell(context, 'Name'),
              _headerCell(context, 'Value'),
            ],
          ),
          ...entries.map((e) {
            return TableRow(
              children: [
                _bodyCell(context, e.key, isKey: true),
                _bodyCell(context, e.value.join('\n')),
              ],
            );
          }),
        ],
      ),
    );
  }

  static Widget _headerCell(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  static Widget _bodyCell(
    BuildContext context,
    String text, {
    bool isKey = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: SelectableText(
        text,
        style: TextStyle(
          fontSize: 13,
          height: 1.35,
          fontWeight: isKey ? FontWeight.w600 : FontWeight.normal,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

/// Request body: pretty JSON when possible, otherwise monospace block.
class ChuckerBodyBlock extends StatelessWidget {
  const ChuckerBodyBlock({super.key, required this.raw, this.forceLtr = false});

  final String raw;
  final bool forceLtr;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final display = ChuckerBodyFormatter.displayText(raw);
    final isJson = ChuckerBodyFormatter.isFormattedJson(raw);

    final block = Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 420),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: SelectableText(
              display,
              textAlign: forceLtr ? TextAlign.left : TextAlign.start,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: isJson ? 12.5 : 12,
                height: 1.45,
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );

    if (!forceLtr) return block;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Align(alignment: Alignment.topLeft, child: block),
    );
  }
}

/// Response body with search field and highlighted matches (LTR for JSON/API).
class ChuckerSearchableResponseBody extends StatefulWidget {
  const ChuckerSearchableResponseBody({super.key, required this.raw});

  final String raw;

  @override
  State<ChuckerSearchableResponseBody> createState() =>
      _ChuckerSearchableResponseBodyState();
}

class _ChuckerSearchableResponseBodyState
    extends State<ChuckerSearchableResponseBody> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final display = ChuckerBodyFormatter.displayText(widget.raw);
    final isJson = ChuckerBodyFormatter.isFormattedJson(widget.raw);
    final query = _searchController.text;
    final matches = chuckerMatchCount(display, query);

    final baseStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: isJson ? 12.5 : 12,
      height: 1.45,
      color: scheme.onSurface,
    );
    final highlightStyle = baseStyle.copyWith(
      backgroundColor: scheme.tertiaryContainer,
      color: scheme.onTertiaryContainer,
      fontWeight: FontWeight.w700,
    );

    final spans = chuckerHighlightSpans(
      text: display,
      query: query,
      baseStyle: baseStyle,
      highlightStyle: highlightStyle,
    );

    final searchRow = TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search in response…',
        prefixIcon: const Icon(Icons.search, size: 22),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
              ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
      ),
    );

    final meta = Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Text(
        query.trim().isEmpty
            ? ''
            : matches == 0
            ? 'No matches'
            : '$matches match${matches == 1 ? '' : 'es'}',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: matches == 0 && query.trim().isNotEmpty
              ? scheme.error
              : scheme.onSurfaceVariant,
        ),
      ),
    );

    final block = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        searchRow,
        meta,
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 420),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: SelectableText.rich(
                  TextSpan(children: spans),
                  textAlign: TextAlign.left,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Align(alignment: Alignment.topLeft, child: block),
    );
  }
}
