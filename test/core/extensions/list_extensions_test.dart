import 'package:dnd_assistant/core/extensions/list_extensions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ListExtensions', () {
    test('addIfNotExists adds once', () {
      final list = <int>[1];
      list.addIfNotExists(2);
      list.addIfNotExists(2);
      expect(list, [1, 2]);
    });

    test('removeIfExists removes when present', () {
      final list = [1, 2, 3];
      list.removeIfExists(2);
      expect(list, [1, 3]);
    });

    test('updateWhere replaces first match', () {
      final list = [1, 2, 3];
      list.updateWhere((e) => e == 2, (e) => e * 10);
      expect(list, [1, 20, 3]);
    });
  });
}
