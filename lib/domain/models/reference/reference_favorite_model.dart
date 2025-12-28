/// Модель избранного элемента справочника (локальное хранилище)
class ReferenceFavorite {
  final String categoryId;
  final String itemId;
  final String? name;
  final String? description;
  final int addedAt;

  const ReferenceFavorite({
    required this.categoryId,
    required this.itemId,
    this.name,
    this.description,
    required this.addedAt,
  });

  factory ReferenceFavorite.fromMap(Map<String, dynamic> map) {
    return ReferenceFavorite(
      categoryId: (map['category_id'] as String?) ?? '',
      itemId: (map['item_id'] as String?) ?? '',
      name: map['name'] as String?,
      description: map['description'] as String?,
      addedAt: (map['added_at'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category_id': categoryId,
      'item_id': itemId,
      'name': name,
      'description': description,
      'added_at': addedAt,
    };
  }
}


