/// Нормализация пользовательского запроса и текста для поиска по справочнику
class ReferenceQueryNormalizer {
  ReferenceQueryNormalizer._();

  /// Приводит строку к нижнему регистру, убирает краевые пробелы,
  /// схлопывает пробелы и убирает «шумовую» пунктуацию по краям токенов
  static String normalize(String input) {
    var s = input.trim().toLowerCase();
    if (s.isEmpty) return s;
    // Ё — е для единообразия с типичным вводом и кэшем
    s = s.replaceAll('ё', 'е');
    s = s.replaceAll(RegExp(r'\s+'), ' ');
    return s;
  }

  /// Разбивает нормализованную строку на токены (без пустых)
  static List<String> tokenize(String normalized) {
    if (normalized.isEmpty) return const [];
    return normalized
        .split(RegExp(r'\s+'))
        .map(_stripEdgePunctuation)
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
  }

  /// Нормализация + токены одним вызовом
  static List<String> normalizeAndTokenize(String input) {
    return tokenize(normalize(input));
  }

  static String _stripEdgePunctuation(String token) {
    var t = token;
    while (t.isNotEmpty && !_isWordChar(t.codeUnitAt(0))) {
      t = t.substring(1);
    }
    while (t.isNotEmpty && !_isWordChar(t.codeUnitAt(t.length - 1))) {
      t = t.substring(0, t.length - 1);
    }
    return t;
  }

  static bool _isWordChar(int code) {
    if (code >= 0x30 && code <= 0x39) return true; // digit
    if (code >= 0x41 && code <= 0x5a) return true; // A-Z
    if (code >= 0x61 && code <= 0x7a) return true; // a-z
    if (code >= 0x0400 && code <= 0x04ff) return true; // кириллица
    if (code == 0x5f) return true; // _
    return false;
  }
}
