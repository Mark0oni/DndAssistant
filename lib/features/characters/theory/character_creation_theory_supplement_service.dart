import '../../../services/open5e_service.dart';
import '../../../services/translate_service.dart';
import 'character_creation_class_open5e_slug_map.dart';
import 'character_creation_theory_kind.dart';

/// Результат короткой подгрузки фрагмента из справочника
class TheorySupplementPreviewOutcome {
  /// Переведённый короткий отрывок или null
  final String? textRu;

  /// Можно ли запросить полный перевод (исходник длиннее превью)
  final bool canLoadFull;

  TheorySupplementPreviewOutcome(this.textRu, {required this.canLoadFull});
}

/// Подгружает фрагменты из внешнего справочника и переводит их
class CharacterCreationTheorySupplementService {
  CharacterCreationTheorySupplementService({
    Open5eService? open5eService,
  }) : _open5e = open5eService ?? Open5eService();

  final Open5eService _open5e;

  /// Кэш в памяти: ключ раздела + класс (для расы/класса)
  static String _baseKey(
    CharacterCreationTheoryKind kind,
    String? selectedClassRu,
  ) =>
      '${kind.name}::${selectedClassRu ?? ''}';

  static final Map<String, String> _previewRuByKey = {};
  static final Map<String, String> _fullRuByKey = {};

  /// Запоминаем полный англ. текст до обрезки: нужен только для второго перевода без повторных запросов к API
  static final Map<String, String> _sourceEnUncutByKey = {};

  /// Части «раса / класс» до склейки — для превью с теми же лимитами, что и раньше
  static final Map<String, String?> _raceSourceEnByKey = {};
  static final Map<String, String?> _classSourceEnByKey = {};

  static final Map<String, bool> _canLoadFullByKey = {};

  /// Превью: короткий перевод; [canLoadFull] подсказывает, показывать ли кнопку расширения
  Future<TheorySupplementPreviewOutcome> loadPreview(
    CharacterCreationTheoryKind kind, {
    String? selectedClassRu,
  }) async {
    final key = _baseKey(kind, selectedClassRu);
    final cached = _previewRuByKey[key];
    if (cached != null && cached.isNotEmpty) {
      return TheorySupplementPreviewOutcome(
        cached,
        canLoadFull: _canLoadFullByKey[key] ?? false,
      );
    }

    final uncutEn = await _composeEnglishUncut(kind, selectedClassRu);
    if (uncutEn == null || uncutEn.trim().isEmpty) {
      _canLoadFullByKey[key] = false;
      return TheorySupplementPreviewOutcome(null, canLoadFull: false);
    }

    final previewEn =
        _composeEnglishPreviewClipped(kind, uncutEn, selectedClassRu, key);
    _sourceEnUncutByKey[key] = uncutEn;
    final canExpand = uncutEn.trim() != previewEn.trim();
    _canLoadFullByKey[key] = canExpand;

    try {
      final ru =
          (await TranslateService.translate(previewEn.trim())).trim();
      if (ru.isEmpty) {
        return TheorySupplementPreviewOutcome(null, canLoadFull: canExpand);
      }
      _previewRuByKey[key] = ru;
      return TheorySupplementPreviewOutcome(ru, canLoadFull: canExpand);
    } catch (_) {
      return TheorySupplementPreviewOutcome(null, canLoadFull: canExpand);
    }
  }

  /// Полный текст с лимитом по символам, чтобы не отправлять в переводчик полотна на десятки страниц
  Future<String?> loadFullTranslated(
    CharacterCreationTheoryKind kind, {
    String? selectedClassRu,
    int safetyMaxChars = 22000,
  }) async {
    final key = _baseKey(kind, selectedClassRu);
    final cachedFull = _fullRuByKey[key];
    if (cachedFull != null && cachedFull.isNotEmpty) {
      return cachedFull;
    }

    String uncut = _sourceEnUncutByKey[key] ?? '';
    if (uncut.trim().isEmpty) {
      uncut = (await _composeEnglishUncut(kind, selectedClassRu))?.trim() ?? '';
    }
    if (uncut.isEmpty) return null;

    final capped = TheorySupplementClip.clip(uncut, maxChars: safetyMaxChars);
    try {
      final ru = (await TranslateService.translate(capped.trim())).trim();
      if (ru.isEmpty) return null;
      _fullRuByKey[key] = ru;
      return ru;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _composeEnglishUncut(
    CharacterCreationTheoryKind kind,
    String? selectedClassRu,
  ) async {
    switch (kind) {
      case CharacterCreationTheoryKind.basicInfo:
        final raw =
            await _open5e.getSectionDescriptionBySlug('leveling-up');
        final t = raw?.trim();
        return (t != null && t.isNotEmpty) ? raw : null;
      case CharacterCreationTheoryKind.abilities:
        final raw = await _open5e.getSectionDescriptionBySlug('abilities');
        final t = raw?.trim();
        return (t != null && t.isNotEmpty) ? raw : null;
      case CharacterCreationTheoryKind.raceAndClass:
        return _mergeRaceAndClassUncut(selectedClassRu);
    }
  }

  /// Тот же превью-обрез, что и раньше (длина консистентна с прошлой версией)
  String _composeEnglishPreviewClipped(
    CharacterCreationTheoryKind kind,
    String uncutMerged,
    String? selectedClassRu,
    String cacheKey,
  ) {
    switch (kind) {
      case CharacterCreationTheoryKind.basicInfo:
      case CharacterCreationTheoryKind.abilities:
        return TheorySupplementClip.clip(uncutMerged, maxChars: 920);
      case CharacterCreationTheoryKind.raceAndClass:
        return _mergeRaceAndClassPreviewForKey(cacheKey, uncutMerged);
    }
  }

  Future<String?> _mergeRaceAndClassUncut(String? selectedClassRu) async {
    final raceEn = await _open5e.getSectionDescriptionBySlug('races');
    final slug =
        CharacterCreationClassOpen5eSlugMap.forRussianLabel(selectedClassRu);
    String classBlock = '';
    if (slug != null) {
      final rawClass = await _open5e.getClassDescriptionBySlug(slug);
      if (rawClass != null && rawClass.trim().isNotEmpty) {
        classBlock = rawClass.trim();
      }
    }
    final raceBlock = raceEn?.trim() ?? '';
    final cacheKey =
        _baseKey(CharacterCreationTheoryKind.raceAndClass, selectedClassRu);

    if (raceBlock.isEmpty && classBlock.isEmpty) {
      _raceSourceEnByKey.remove(cacheKey);
      _classSourceEnByKey.remove(cacheKey);
      return null;
    }

    _raceSourceEnByKey[cacheKey] =
        raceBlock.isNotEmpty ? raceBlock : null;
    _classSourceEnByKey[cacheKey] =
        classBlock.isNotEmpty ? classBlock : null;
    if (raceBlock.isNotEmpty && classBlock.isEmpty) return raceEn;
    if (raceBlock.isEmpty && classBlock.isNotEmpty) return classBlock;
    return '$raceBlock\n\n$classBlock';
  }

  /// Превью как в старой логике: отдельные клипы расы (~800) и класса (~650)
  String _mergeRaceAndClassPreviewForKey(String cacheKey, String fallbackMerged) {
    final race = _raceSourceEnByKey[cacheKey]?.trim() ?? '';
    final cls = _classSourceEnByKey[cacheKey]?.trim() ?? '';

    final clippedRace =
        race.isNotEmpty ? TheorySupplementClip.clip(race, maxChars: 800) : '';
    final clippedClass =
        cls.isNotEmpty ? TheorySupplementClip.clip(cls, maxChars: 650) : '';

    if (clippedRace.isEmpty && clippedClass.isEmpty) {
      return TheorySupplementClip.clip(fallbackMerged, maxChars: 920);
    }
    if (clippedRace.isNotEmpty && clippedClass.isEmpty) return clippedRace;
    if (clippedRace.isEmpty && clippedClass.isNotEmpty) return clippedClass;
    return '$clippedRace\n\n$clippedClass';
  }
}

/// Обрезка длинного текста до «превью» с многоточием
class TheorySupplementClip {
  TheorySupplementClip._();

  static String clip(String? raw, {int maxChars = 920}) {
    if (raw == null) return '';
    var t = raw.replaceAll('\r\n', '\n').trim();
    if (t.isEmpty) return '';
    if (t.length <= maxChars) return t;
    final cut = t.substring(0, maxChars).trimRight();
    final boundary = cut.lastIndexOf(RegExp(r'\n\n|[.!?]\s'));
    final useLen = boundary > maxChars ~/ 4 ? boundary + 1 : cut.length;
    return '${cut.substring(0, useLen).trim()}…';
  }
}
