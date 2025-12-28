/// Модель категории справочника
class ReferenceCategory {
  final String id;
  final String name;
  final String description;
  final String icon; // Имя иконки Material Icons

  const ReferenceCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
  });

  factory ReferenceCategory.fromJson(Map<String, dynamic> json) {
    return ReferenceCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
    };
  }
}
