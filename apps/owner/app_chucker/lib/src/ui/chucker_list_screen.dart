import 'package:flutter/material.dart';

import '../chucker_http_log.dart';
import '../chucker_store.dart';
import 'chucker_app_bar.dart';
import 'chucker_detail_screen.dart';

class ChuckerListScreen extends StatelessWidget {
  const ChuckerListScreen({super.key, required this.store});

  final ChuckerStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final logs = store.logs;
        return Scaffold(
          appBar: ChuckerAppBar(
            title: 'HTTP session',
            actions: [
              if (logs.isNotEmpty)
                IconButton(
                  tooltip: 'Clear session',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    store.clear();
                  },
                ),
            ],
          ),
          body: logs.isEmpty
              ? const Center(child: Text('No requests captured yet'))
              : ListView.separated(
                  itemCount: logs.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return _ChuckerTile(
                      log: log,
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => ChuckerDetailScreen(log: log),
                          ),
                        );
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}

class _ChuckerTile extends StatelessWidget {
  const _ChuckerTile({required this.log, required this.onTap});

  final ChuckerHttpLog log;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final path = Uri.tryParse(log.uri)?.path ?? log.uri;
    Color dot;
    if (log.loading) {
      dot = Colors.orange;
    } else if (log.statusCode != null &&
        log.statusCode! >= 200 &&
        log.statusCode! < 300) {
      dot = Colors.green;
    } else {
      dot = Colors.redAccent;
    }

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: dot.withValues(alpha: 0.2),
        foregroundColor: dot,
        child: Text(
          log.loading ? '…' : '${log.statusCode ?? '—'}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      title: Text(
        '${log.method} $path',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        log.loading
            ? 'In flight…'
            : '${log.durationMs ?? '—'} ms · ${log.startedAt.toIso8601String()}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
