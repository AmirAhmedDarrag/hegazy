import 'package:flutter/foundation.dart';

import '../../domain/paginated_result.dart';

/// Generic paged API payload (e.g. TMDB: `page`, `results`, `total_pages`).
@immutable
class PaginatedModel<T> {
  const PaginatedModel({
    required this.page,
    required this.items,
    required this.totalPages,
  });

  /// Parses maps shaped like `{ page, total_pages }`.
  factory PaginatedModel.fromJson(
    Map<String, dynamic> json, {
    required T Function(Map<String, dynamic> json) itemFromJson,
  }) {
    final raw = json['results'] as List<dynamic>? ?? [];
    return PaginatedModel<T>(
      page: (json['page'] as num?)?.toInt() ?? 1,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      items: raw
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => itemFromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  final int page;
  final List<T> items;
  final int totalPages;

  bool get hasMore => page < totalPages;

  PaginatedResult<E> toEntity<E>(E Function(T item) mapItem) {
    return PaginatedResult<E>(
      items: items.map(mapItem).toList(),
      page: page,
      hasMore: hasMore,
    );
  }
}
