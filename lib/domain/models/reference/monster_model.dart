/// Модель монстра.
class Monster {
  final String slug;
  final String name;
  final String size;
  final String type;
  final String alignment;
  final int armorClass;
  final int hitPoints;
  final String hitDice;
  final String challengeRating;
  final Map<String, dynamic> speed;
  final int strength;
  final int dexterity;
  final int constitution;
  final int intelligence;
  final int wisdom;
  final int charisma;

  Monster({
    required this.slug,
    required this.name,
    required this.size,
    required this.type,
    required this.alignment,
    required this.armorClass,
    required this.hitPoints,
    required this.hitDice,
    required this.challengeRating,
    required this.speed,
    required this.strength,
    required this.dexterity,
    required this.constitution,
    required this.intelligence,
    required this.wisdom,
    required this.charisma,
  });

  factory Monster.fromJson(Map<String, dynamic> json) {
    return Monster(
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
      size: json['size'] ?? '',
      type: json['type'] ?? '',
      alignment: json['alignment'] ?? '',
      armorClass: json['armor_class'] ?? 10,
      hitPoints: json['hit_points'] ?? 10,
      hitDice: json['hit_dice'] ?? '',
      challengeRating: json['challenge_rating'] ?? '',
      speed: json['speed'] is Map<String, dynamic> ? json['speed'] : {},
      strength: json['strength'] ?? 10,
      dexterity: json['dexterity'] ?? 10,
      constitution: json['constitution'] ?? 10,
      intelligence: json['intelligence'] ?? 10,
      wisdom: json['wisdom'] ?? 10,
      charisma: json['charisma'] ?? 10,
    );
  }
}
