import 'reference_query_normalizer.dart';

/// Синонимы и алиасы игровых терминов (RU/EN/сокращения) для расширения поискового запроса
/// Не содержит UI-текстов — только ключи нормализованного поиска
class ReferenceSearchSynonyms {
  ReferenceSearchSynonyms._();

  /// Карта: канонический токен — список дополнительных токенов для поиска (уже в нижнем регистре)
  static final Map<String, List<String>> _tokenExpansions = {
    // Концентрация
    'concentration': ['концентрация', 'концентрации', 'концентрироваться'],
    'концентрация': ['concentration'],
    'концентрации': ['concentration'],
    // Класс доспеха / AC
    'ac': ['armor', 'class', 'класс', 'доспех', 'доспеха', 'кд'],
    'кд': ['ac', 'armor', 'class', 'класс', 'доспех'],
    'класс': ['class', 'доспех', 'armor'],
    'доспех': ['armor', 'class', 'ac', 'кд'],
    'доспеха': ['armor', 'class', 'ac', 'кд'],
    'armor': ['доспех', 'класс', 'ac'],
    // Спасброски
    'спас': ['спасбросок', 'спасброска', 'спасброски', 'saving', 'throw', 'throws'],
    'спасбросок': ['saving', 'throw', 'throws', 'спас'],
    'спасброска': ['saving', 'throw', 'throws'],
    'спасброски': ['saving', 'throw', 'throws'],
    'saving': ['спасбросок', 'спас'],
    'throw': ['спасбросок', 'throws'],
    'throws': ['спасброски', 'saving'],
    // Инициатива
    'иница': ['инициатива', 'инициативы', 'initiative'],
    'инициатив': ['инициатива', 'initiative'],
    'инициатива': ['initiative'],
    'инициативы': ['initiative'],
    'initiative': ['инициатива'],
    // Бонусное действие
    'bonus': ['бонус', 'бонусное', 'действие'],
    'action': ['действие', 'действия'],
    'bonusaction': ['бонусное', 'действие', 'бонус'],
    'бонусное': ['bonus', 'action'],
    'бонус': ['bonus'],
    // Невидимость
    'invisible': ['невидимость', 'невидимости', 'невидим'],
    'invisibility': ['невидимость', 'невидимости'],
    'невидимость': ['invisible', 'invisibility'],
    'невидимости': ['invisible', 'invisibility'],
    'невидим': ['invisible'],
    // Пассивная внимательность
    'passive': ['пассив', 'пассивная', 'внимательность', 'perception'],
    'perception': ['внимательность', 'пассив', 'passive'],
    'пассивка': ['passive', 'perception', 'внимательность', 'пассивная'],
    'пассив': ['passive', 'perception'],
    'пассивная': ['passive', 'perception'],
    'внимательность': ['perception', 'passive'],
    // Частые англ. аббревиатуры в JSON Open5e
    'dc': ['сложность', 'сложности'],
    'hp': ['хит', 'хиты', 'здоровье', 'hit', 'points'],
    'хиты': ['hp', 'hit', 'points'],
    'хитов': ['hp', 'hit', 'points'],
    // Карта соответствий для раздела основных правил в Open5e
    'раунд': ['round', 'ход'],
    'ход': ['turn', 'раунд', 'action'],
    'round': ['раунд', 'ход'],
    'turn': ['ход', 'раунд'],
    'атака': ['attack', 'attackroll', 'attack'],
    'attack': ['атака', 'бросок', 'атаки'],
    'урон': ['damage', 'hp'],
    'damage': ['урон', 'хиты'],
    'чек': ['проверка', 'check', 'ability'],
    'проверка': ['check', 'ability', 'skill'],
    'заклинание': ['spell', 'slot', 'cantrip', 'магия'],
    'магия': ['spell', 'заклинание', 'slot'],
    'слот': ['spell', 'slot', 'заклинание'],
    'кантрип': ['cantrip', 'заговор'],
    'заговор': ['cantrip', 'кантрип'],
    'реакция': ['reaction'],
    'мастер': ['dm', 'dungeonmaster'],
    'dm': ['мастер', 'dungeonmaster'],
    'первая': ['first', 'новичок', 'сессия'],
  };

  /// Добавляет к набору токенов все известные расширения (без дублей)
  static Set<String> expandTokens(Iterable<String> tokens) {
    final out = <String>{};
    for (final t in tokens) {
      if (t.isEmpty) continue;
      out.add(t);
      final extra = _tokenExpansions[t];
      if (extra != null) {
        out.addAll(extra);
      }
      // Составные фразы из двух токенов подряд обрабатываются на уровне запроса
      // через отдельный проход в [expandPhrase]
    }
    return out;
  }

  /// Расширяет биграммы в нормализованной строке (например «bonus action»)
  static Set<String> expandFromNormalizedPhrase(String normalized) {
    final tokens = ReferenceQueryNormalizer.tokenize(normalized);
    final expanded = expandTokens(tokens);
    for (var i = 0; i < tokens.length - 1; i++) {
      final bigram = '${tokens[i]} ${tokens[i + 1]}'.replaceAll(' ', '');
      final bg = '${tokens[i]}_${tokens[i + 1]}';
      if (_tokenExpansions.containsKey(bigram)) {
        expanded.addAll(_tokenExpansions[bigram]!);
      }
      if (_tokenExpansions.containsKey(bg)) {
        expanded.addAll(_tokenExpansions[bg]!);
      }
    }
    // Явная биграмма bonus + action
    if (tokens.contains('bonus') && tokens.contains('action')) {
      expanded.addAll(const ['бонусное', 'действие', 'бонус']);
    }
    return expanded;
  }
}
