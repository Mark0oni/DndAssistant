import '../../models/reference/reference_favorite_model.dart';
import '../../models/reference/reference_item_model.dart';
import 'reference_query_normalizer.dart';
import 'reference_search_document.dart';
import 'reference_search_synonyms.dart';

/// Ранжирование результатов поиска по релевантности (веса полей + мягкое fuzzy)
class ReferenceSearchRanker {
  ReferenceSearchRanker._();

  static const double _weightTitle = 120;
  static const double _weightTitleEn = 100;
  static const double _weightSlug = 70;
  static const double _weightSummary = 55;
  static const double _weightBody = 18;
  static const double _fuzzyFactor = 0.55;

  /// Подготовка множества токенов запроса с синонимами
  static Set<String> queryTokenSet(String rawQuery) {
    final normalized = ReferenceQueryNormalizer.normalize(rawQuery);
    if (normalized.isEmpty) return {};
    return ReferenceSearchSynonyms.expandFromNormalizedPhrase(normalized);
  }

  /// Скор для одного элемента; 0 если ни один токен не дал вклада
  static double scoreDocument(
    ReferenceSearchDocument doc,
    Set<String> queryTokens,
  ) {
    if (queryTokens.isEmpty) return 0;

    final nameLower = doc.nameDisplay.toLowerCase();
    final nameEn = doc.nameEn;
    final summaryLower = doc.summary.toLowerCase();

    var sum = 0.0;
    var missed = 0;
    for (final token in queryTokens) {
      if (token.isEmpty) continue;
      final best = _bestTokenScore(
        token,
        slug: doc.slug,
        nameLower: nameLower,
        nameEn: nameEn,
        summaryLower: summaryLower,
        bodyLower: doc.fullTextLower,
      );
      if (best <= 0) {
        missed++;
        continue;
      }
      sum += best;
    }

    if (sum < 1e-6) return 0;
    // Не все токены нашлись — снижаем итог (мягкое требование совпадения всех слов)
    if (missed > 0) {
      sum *= 0.55 / (0.55 + missed * 0.25);
    }
    return sum;
  }

  static double _bestTokenScore(
    String token, {
    required String slug,
    required String nameLower,
    required String nameEn,
    required String summaryLower,
    required String bodyLower,
  }) {
    var best = 0.0;

    best = _max(best, _matchStrength(token, slug) * _weightSlug);
    best = _max(best, _matchStrength(token, nameLower) * _weightTitle);
    if (nameEn.isNotEmpty) {
      best = _max(best, _matchStrength(token, nameEn) * _weightTitleEn);
    }
    best = _max(best, _matchStrength(token, summaryLower) * _weightSummary);
    best = _max(best, _matchStrength(token, bodyLower) * _weightBody);

    return best;
  }

  static double _matchStrength(String token, String haystack) {
    if (token.isEmpty || haystack.isEmpty) return 0;
    if (haystack.contains(token)) return 1.0;

    // Префикс слова (граница: начало строки или не-буква)
    final boundary = RegExp(r'(^|[^\w\u0400-\u04FF])' + RegExp.escape(token));
    if (boundary.hasMatch(haystack)) return 0.92;

    if (token.length >= 4) {
      if (_hasFuzzySubstring(haystack, token, maxDistance: 1)) {
        return _fuzzyFactor;
      }
    }

    return 0;
  }

  /// Грубый fuzzy: ищет окно в haystack с Левенштейном <= maxDistance для коротких строк
  static bool _hasFuzzySubstring(String haystack, String needle, {required int maxDistance}) {
    if (needle.length > haystack.length) {
      return _levenshtein(needle, haystack) <= maxDistance;
    }
    final limit = haystack.length - needle.length;
    for (var i = 0; i <= limit + 4 && i <= haystack.length; i++) {
      final end = (i + needle.length + maxDistance).clamp(0, haystack.length);
      if (end <= i) continue;
      final slice = haystack.substring(i, end);
      if (_levenshtein(needle, slice) <= maxDistance) return true;
    }
    return false;
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    final m = a.length;
    final n = b.length;
    var v0 = List<int>.generate(n + 1, (i) => i);
    var v1 = List<int>.filled(n + 1, 0);
    for (var i = 0; i < m; i++) {
      v1[0] = i + 1;
      for (var j = 0; j < n; j++) {
        final cost = a.codeUnitAt(i) == b.codeUnitAt(j) ? 0 : 1;
        v1[j + 1] = _min3(
          v1[j] + 1,
          v0[j + 1] + 1,
          v0[j] + cost,
        );
      }
      final tmp = v0;
      v0 = v1;
      v1 = tmp;
    }
    return v0[n];
  }

  static int _min3(int a, int b, int c) {
    if (a <= b && a <= c) return a;
    if (b <= c) return b;
    return c;
  }

  static double _max(double a, double b) => a > b ? a : b;

  /// Ранжирует элементы справочника; [jsonBySlug] — сырой JSON кэша по slug (усиливает поиск по телу)
  static List<ReferenceItem> rankReferenceItems(
    List<ReferenceItem> items,
    String categoryId,
    String rawQuery,
    Map<String, Map<String, dynamic>> jsonBySlug,
  ) {
    final tokens = queryTokenSet(rawQuery);
    if (tokens.isEmpty || rawQuery.trim().isEmpty) {
      return List<ReferenceItem>.from(items);
    }

    final scored = <({ReferenceItem item, double score})>[];
    for (final item in items) {
      final raw = jsonBySlug[item.id];
      final doc = ReferenceSearchDocument.fromItem(
        item,
        categoryId,
        rawJson: raw,
      );
      final s = scoreDocument(doc, tokens);
      if (s > 0) {
        scored.add((item: item, score: s));
      }
    }

    if (scored.isEmpty) {
      // Активный поиск без релевантных совпадений — пустая выдача
      if (tokens.isNotEmpty) return [];
      return List<ReferenceItem>.from(items);
    }

    scored.sort((a, b) {
      final c = b.score.compareTo(a.score);
      if (c != 0) return c;
      return a.item.name.compareTo(b.item.name);
    });

    final seen = <String>{};
    final out = <ReferenceItem>[];
    for (final e in scored) {
      if (seen.add(e.item.id)) {
        out.add(e.item);
      }
    }
    return out;
  }

  /// Ранжирование избранного по полям карточки
  static List<ReferenceFavorite> rankFavorites(
    List<ReferenceFavorite> favorites,
    String rawQuery,
  ) {
    final tokens = queryTokenSet(rawQuery);
    if (tokens.isEmpty || rawQuery.trim().isEmpty) {
      return List<ReferenceFavorite>.from(favorites);
    }

    final scored = <({ReferenceFavorite fav, double score})>[];
    for (final fav in favorites) {
      final doc = ReferenceSearchDocument.fromFavoriteFields(
        itemId: fav.itemId,
        name: fav.name ?? '',
        description: fav.description ?? '',
      );
      final s = scoreDocument(doc, tokens);
      if (s > 0) {
        scored.add((fav: fav, score: s));
      }
    }

    if (scored.isEmpty) {
      return [];
    }

    scored.sort((a, b) {
      final c = b.score.compareTo(a.score);
      if (c != 0) return c;
      return b.fav.addedAt.compareTo(a.fav.addedAt);
    });

    return scored.map((e) => e.fav).toList(growable: false);
  }
}
