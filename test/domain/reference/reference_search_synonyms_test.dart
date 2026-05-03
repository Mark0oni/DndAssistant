import 'package:dnd_assistant/domain/reference/search/reference_search_ranker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReferenceSearchSynonyms', () {
    test('расширяет спасбросок и сокращения', () {
      final tokens = ReferenceSearchRanker.queryTokenSet('спас');
      expect(tokens.contains('спасбросок'), isTrue);
      expect(tokens.contains('saving'), isTrue);
    });

    test('расширяет инициативу по сокращению', () {
      final tokens = ReferenceSearchRanker.queryTokenSet('иница');
      expect(tokens.contains('инициатива'), isTrue);
      expect(tokens.contains('initiative'), isTrue);
    });
  });
}
