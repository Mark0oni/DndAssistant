import 'package:dnd_assistant/core/utils/json_decoder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JsonDecoder', () {
    test('decodeMapInt parses valid JSON map', () {
      final fb = <String, int>{'a': 1};
      expect(JsonDecoder.decodeMapInt('{"b":2}', fb), {'b': 2});
    });

    test('decodeMapInt returns fallback on bad input', () {
      final fb = <String, int>{'x': 1};
      expect(JsonDecoder.decodeMapInt('not json', fb), fb);
      expect(JsonDecoder.decodeMapInt(null, fb), fb);
    });

    test('decodeMapBool', () {
      expect(
        JsonDecoder.decodeMapBool('{"ok":true,"no":false}'),
        {'ok': true, 'no': false},
      );
    });

    test('decodeListString and decodeListInt', () {
      expect(JsonDecoder.decodeListString('["a","b"]'), ['a', 'b']);
      expect(JsonDecoder.decodeListInt('[1,2]'), [1, 2]);
    });

    test('decodeSpellSlots', () {
      final m = JsonDecoder.decodeSpellSlots(
        '{"1":{"max":2,"used":1}}',
      );
      expect(m['1'], {'max': 2, 'used': 1});
    });
  });
}
