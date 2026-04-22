/// Модель заклинания.
class Spell {
  final String slug;
  final String name;
  final String desc;
  final String higherLevel;
  final String range;
  final String components;
  final String material;
  final String ritual;
  final String duration;
  final String concentration;
  final String castingTime;
  final String level;
  final String school;
  final String dndClass;

  Spell({
    required this.slug,
    required this.name,
    required this.desc,
    this.higherLevel = '',
    this.range = '',
    this.components = '',
    this.material = '',
    this.ritual = '',
    this.duration = '',
    this.concentration = '',
    this.castingTime = '',
    this.level = '',
    this.school = '',
    this.dndClass = '',
  });

  factory Spell.fromJson(Map<String, dynamic> json) {
    return Spell(
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
      desc: json['desc'] ?? '',
      higherLevel: json['higher_level'] ?? '',
      range: json['range'] ?? '',
      components: json['components'] ?? '',
      material: json['material'] ?? '',
      ritual: json['ritual'] ?? '',
      duration: json['duration'] ?? '',
      concentration: json['concentration'] ?? '',
      castingTime: json['casting_time'] ?? '',
      level: json['level'] ?? '',
      school: json['school'] ?? '',
      dndClass: json['dnd_class'] ?? '',
    );
  }
}
