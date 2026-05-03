/// Базовая модель элемента справочника
class ReferenceItem {
  final String id;
  final String name;
  final String description;
  final Map<String, dynamic> data; // Дополнительные данные в зависимости от типа

  const ReferenceItem({
    required this.id,
    required this.name,
    required this.description,
    this.data = const {},
  });

  factory ReferenceItem.fromJson(Map<String, dynamic> json) {
    return ReferenceItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'data': data,
    };
  }

  /// Оригинальное имя (EN из источника/кэша), если нужно показать язык источника
  String get nameOriginal {
    final en = data['name_en']?.toString().trim();
    if (en != null && en.isNotEmpty) return en;
    return name;
  }

  // Геттеры для удобного доступа к данным
  String? getString(String key) => data[key]?.toString();
  int? getInt(String key) => data[key] is int ? data[key] as int : int.tryParse(data[key]?.toString() ?? '');
  List<String>? getStringList(String key) {
    final value = data[key];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return null;
  }
}

