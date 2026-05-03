import 'reference_human_readable_dictionary.dart';

/// Детерминированная подстановка частых английских игровых терминов из JSON
/// (типы урона, размеры, мировоззрение, монеты, единицы веса/длины) — без вызова API
class ReferenceGameTermsLocalizer {
  ReferenceGameTermsLocalizer._();

  static const Map<String, String> _coinSuffix = {
    'cp': 'мм',
    'sp': 'см',
    'ep': 'эм',
    'gp': 'зм',
    'pp': 'пм',
  };

  static List<MapEntry<String, String>>? _sortedDictionaryEntries;

  static List<MapEntry<String, String>> _dictionaryEntriesLongestFirst() {
    return _sortedDictionaryEntries ??= () {
      final entries = ReferenceHumanReadableDictionary.valueMap.entries
          .map(
            (e) => MapEntry(e.key.trim().toLowerCase(), e.value),
          )
          .where((e) => e.key.isNotEmpty)
          .toList(growable: false);
      entries.sort((a, b) => b.key.length.compareTo(a.key.length));
      return entries;
    }();
  }

  /// Применяет замены к уже нормализованной строке (после trim, без сырого JSON)
  static String localize(String input) {
    var text = input;
    if (text.trim().isEmpty) return text;

    text = _localizeCoins(text);
    text = _localizeWeight(text);
    text = _localizeFeet(text);
    text = _localizeDictionaryPhrases(text);
    return text;
  }

  static String _localizeCoins(String text) {
    return text.replaceAllMapped(
      RegExp(r'(\d+(?:\.\d+)?)\s*(cp|sp|ep|gp|pp)\b', caseSensitive: false),
      (m) {
        final amount = m.group(1) ?? '';
        final code = (m.group(2) ?? '').toLowerCase();
        final ru = _coinSuffix[code];
        if (ru == null) return m.group(0) ?? '';
        return '$amount $ru';
      },
    );
  }

  static String _localizeWeight(String text) {
    return text.replaceAllMapped(
      RegExp(
        r'(\d+(?:\.\d+)?)\s*(lb\.|lbs|lb)\b',
        caseSensitive: false,
      ),
      (m) {
        final amount = m.group(1) ?? '';
        return '$amount фнт.';
      },
    );
  }

  static String _localizeFeet(String text) {
    return text.replaceAllMapped(
      RegExp(
        r'(\d+(?:\.\d+)?)\s*(ft\.|ft)\b',
        caseSensitive: false,
      ),
      (m) {
        final amount = m.group(1) ?? '';
        return '$amount фт';
      },
    );
  }

  static String _localizeDictionaryPhrases(String text) {
    var out = text;
    for (final e in _dictionaryEntriesLongestFirst()) {
      final key = e.key;
      final value = e.value;
      if (key.contains(' ')) {
        out = out.replaceAll(RegExp(RegExp.escape(key), caseSensitive: false), value);
      } else {
        out = out.replaceAll(
          RegExp('\\b${RegExp.escape(key)}\\b', caseSensitive: false),
          value,
        );
      }
    }
    return out;
  }
}
