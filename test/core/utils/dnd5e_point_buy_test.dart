import 'package:dnd_assistant/core/utils/dnd5e_point_buy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Dnd5ePointBuy', () {
    test('costFrom8 matches PHB table for 8–15', () {
      expect(Dnd5ePointBuy.costFrom8(8), 0);
      expect(Dnd5ePointBuy.costFrom8(9), 1);
      expect(Dnd5ePointBuy.costFrom8(13), 5);
      expect(Dnd5ePointBuy.costFrom8(15), 9);
    });

    test('totalSpent for standard array sums to 27', () {
      const scores = {
        'str': 15,
        'dex': 14,
        'con': 13,
        'int': 12,
        'wis': 10,
        'cha': 8,
      };
      expect(Dnd5ePointBuy.totalSpent(scores), 27);
      expect(Dnd5ePointBuy.pointsRemaining(scores), 0);
    });

    test('allowedBoundsForKey respects pool', () {
      final base = {
        'str': 8,
        'dex': 8,
        'con': 8,
        'int': 8,
        'wis': 8,
        'cha': 8,
      };
      final bounds = Dnd5ePointBuy.allowedBoundsForKey('str', base);
      expect(bounds.min, Dnd5ePointBuy.minScore);
      expect(bounds.max, Dnd5ePointBuy.maxScore);
    });
  });
}
