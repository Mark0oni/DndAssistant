import 'reference_item_model.dart';

/// Модель ответа от Open5e API с пагинацией
class Open5eApiResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<ReferenceItem> results;

  const Open5eApiResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory Open5eApiResponse.fromJson(
    Map<String, dynamic> json,
    ReferenceItem Function(Map<String, dynamic>) itemConverter,
  ) {
    final results = (json['results'] as List)
        .map((item) => itemConverter(item as Map<String, dynamic>))
        .toList();

    return Open5eApiResponse(
      count: json['count'] as int? ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: results,
    );
  }

  bool get hasNext => next != null && next!.isNotEmpty;
  bool get hasPrevious => previous != null && previous!.isNotEmpty;
}
