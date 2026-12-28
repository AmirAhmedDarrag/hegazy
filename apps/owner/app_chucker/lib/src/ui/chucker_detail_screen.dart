import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../chucker_http_log.dart';
import 'chucker_app_bar.dart';
import 'chucker_detail_widgets.dart';

class ChuckerDetailScreen extends StatelessWidget {
  const ChuckerDetailScreen({super.key, required this.log});

  final ChuckerHttpLog log;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ChuckerAppBar(
        title: log.method,
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final text = log.buildShareText();
              final box = context.findRenderObject() as RenderBox?;
              final origin = box == null
                  ? null
                  : box.localToGlobal(Offset.zero) & box.size;
              await SharePlus.instance.share(
                ShareParams(text: text, sharePositionOrigin: origin),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: 'Overview',
            child: ChuckerOverviewCard(log: log),
          ),
          if (log.requestHeaders != null && log.requestHeaders!.isNotEmpty)
            _Section(
              title: 'Request headers',
              child: ChuckerHeadersTable(headers: log.requestHeaders!),
            ),
          if (log.requestBody != null && log.requestBody!.isNotEmpty)
            _Section(
              title: 'Request body',
              child: ChuckerBodyBlock(raw: log.requestBody!),
            ),
          if (log.responseHeaders != null && log.responseHeaders!.isNotEmpty)
            _Section(
              title: 'Response headers',
              child: ChuckerHeadersTable(headers: log.responseHeaders!),
            ),
          if (log.responseBody != null && log.responseBody!.isNotEmpty)
            _Section(
              title: 'Response body',
              child: ChuckerSearchableResponseBody(raw: log.responseBody!),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
