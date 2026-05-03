import '../../models/reference/reference_item_model.dart';

/// Представление элемента справочника для скоринга релевантности поиска
class ReferenceSearchDocument {
  const ReferenceSearchDocument({
    required this.slug,
    required this.nameDisplay,
    required this.nameEn,
    required this.summary,
    required this.fullTextLower,
  });

  final String slug;
  /// Имя для отображения (обычно RU)
  final String nameDisplay;
  /// Оригинальное имя (EN), если есть
  final String nameEn;
  /// Краткое описание / подзаголовок списка
  final String summary;
  /// Объединённый нижний регистр текст для «тела» (метаданные + json-поля)
  final String fullTextLower;

  /// Собирает документ из [ReferenceItem] и идентификатора категории
  static ReferenceSearchDocument fromItem(
    ReferenceItem item,
    String categoryId, {
    Map<String, dynamic>? rawJson,
  }) {
    final slug = item.id.trim().toLowerCase();
    final nameDisplay = item.name.trim();
    final nameEn = (item.data['name_en']?.toString() ?? '').trim().toLowerCase();
    final summary = item.description.trim();

    final bodyParts = <String>[
      item.id,
      nameDisplay,
      nameEn,
      summary,
    ];

    void add(dynamic v) {
      if (v == null) return;
      if (v is String && v.trim().isNotEmpty) {
        bodyParts.add(v);
      } else if (v is List) {
        for (final e in v) {
          add(e);
        }
      } else if (v is Map) {
        for (final e in v.values) {
          add(e);
        }
      } else {
        bodyParts.add(v.toString());
      }
    }

    for (final e in item.data.entries) {
      if (e.key.startsWith('__')) continue;
      add(e.value);
    }

    if (categoryId == 'beginner_rules') {
      add(item.data['category']);
      add(item.data['aliases']);
      add(item.data['tags']);
      add(item.data['relatedIds']);
      add(item.data['sections']);
      add(item.data['bodyPreview']);
    }

    if (rawJson != null) {
      add(rawJson['name']);
      add(rawJson['name_ru']);
      add(rawJson['name_en']);
      add(rawJson['desc']);
      add(rawJson['desc_ru']);
      add(rawJson['slug']);
      final data = rawJson['data'];
      if (data is Map<String, dynamic>) {
        add(data);
      }
    }

    final fullText = bodyParts.join('\n').toLowerCase();

    return ReferenceSearchDocument(
      slug: slug,
      nameDisplay: nameDisplay,
      nameEn: nameEn,
      summary: summary,
      fullTextLower: fullText,
    );
  }

  /// Для избранного и неполных карточек — только имя, описание и slug
  static ReferenceSearchDocument fromFavoriteFields({
    required String itemId,
    required String name,
    required String description,
  }) {
    final slug = itemId.trim().toLowerCase();
    final n = name.trim();
    final d = description.trim();
    return ReferenceSearchDocument(
      slug: slug,
      nameDisplay: n,
      nameEn: '',
      summary: d,
      fullTextLower: '$slug\n$n\n$d'.toLowerCase(),
    );
  }
}
