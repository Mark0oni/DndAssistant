/// Покупка характеристик по правилам основной книги D&D 5e (27 очков, базовые значения 8–15)
class Dnd5ePointBuy {
  Dnd5ePointBuy._();

  static const int poolPoints = 27;
  static const int minScore = 8;
  static const int maxScore = 15;

  /// Стоимость относительно 8-й характеристики (индекс = score − 8)
  static const List<int> _costFromEight = [
    0,
    1,
    2,
    3,
    4,
    5,
    7,
    9,
  ];

  static int costFrom8(int score) {
    final s = score.clamp(minScore, maxScore);
    return _costFromEight[s - minScore];
  }

  static int totalSpent(Map<String, int> abilityScoresRu) {
    var t = 0;
    for (final v in abilityScoresRu.values) {
      t += costFrom8(v.clamp(minScore, maxScore));
    }
    return t;
  }

  static int pointsRemaining(Map<String, int> abilityScoresRu) =>
      poolPoints - totalSpent(abilityScoresRu);

  /// Инклюзивный диапазон значений для выбранной характеристики при текущих остальных
  static ({int min, int max}) allowedBoundsForKey(
    String rusKey,
    Map<String, int> abilityScoresRu,
  ) {
    final othersSum = abilityScoresRu.entries
        .where((e) => e.key != rusKey)
        .fold<int>(
          0,
          (a, e) => a + costFrom8(e.value.clamp(minScore, maxScore)),
        );

    var hi = maxScore;
    while (hi >= minScore && costFrom8(hi) + othersSum > poolPoints) {
      hi--;
    }
    if (hi < minScore) {
      final cur =
          abilityScoresRu[rusKey]?.clamp(minScore, maxScore) ?? minScore;
      return (min: cur, max: cur);
    }
    return (min: minScore, max: hi);
  }
}
