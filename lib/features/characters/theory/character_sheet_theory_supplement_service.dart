import '../../../services/open5e_service.dart';
import '../../../services/translate_service.dart';
import 'character_creation_theory_supplement_service.dart'
    show TheorySupplementClip, TheorySupplementPreviewOutcome;
import 'character_sheet_theory_kind.dart';

/// Подгружает фрагменты из внешнего справочника (Open5e) и переводит их для подсказок листа персонажа
class CharacterSheetTheorySupplementService {
  CharacterSheetTheorySupplementService({
    Open5eService? open5eService,
  }) : _open5e = open5eService ?? Open5eService();

  final Open5eService _open5e;

  static String _key(CharacterSheetTheoryKind kind) => kind.name;

  static final Map<String, String> _previewRuByKey = {};
  static final Map<String, String> _fullRuByKey = {};
  static final Map<String, String> _sourceEnUncutByKey = {};
  static final Map<String, bool> _canLoadFullByKey = {};

  Future<TheorySupplementPreviewOutcome> loadPreview(
    CharacterSheetTheoryKind kind,
  ) async {
    final key = _key(kind);
    final cached = _previewRuByKey[key];
    if (cached != null && cached.isNotEmpty) {
      return TheorySupplementPreviewOutcome(
        cached,
        canLoadFull: _canLoadFullByKey[key] ?? false,
      );
    }

    final uncutEn = await _composeEnglishUncut(kind);
    if (uncutEn == null || uncutEn.trim().isEmpty) {
      _canLoadFullByKey[key] = false;
      return TheorySupplementPreviewOutcome(null, canLoadFull: false);
    }

    final previewEn = TheorySupplementClip.clip(uncutEn, maxChars: 920);
    _sourceEnUncutByKey[key] = uncutEn;
    final canExpand = uncutEn.trim() != previewEn.trim();
    _canLoadFullByKey[key] = canExpand;

    try {
      final ru = (await TranslateService.translate(previewEn.trim())).trim();
      if (ru.isEmpty) {
        return TheorySupplementPreviewOutcome(null, canLoadFull: canExpand);
      }
      _previewRuByKey[key] = ru;
      return TheorySupplementPreviewOutcome(ru, canLoadFull: canExpand);
    } catch (_) {
      return TheorySupplementPreviewOutcome(null, canLoadFull: canExpand);
    }
  }

  Future<String?> loadFullTranslated(
    CharacterSheetTheoryKind kind, {
    int safetyMaxChars = 22000,
  }) async {
    final key = _key(kind);
    final cachedFull = _fullRuByKey[key];
    if (cachedFull != null && cachedFull.isNotEmpty) return cachedFull;

    String uncut = _sourceEnUncutByKey[key] ?? '';
    if (uncut.trim().isEmpty) {
      uncut = (await _composeEnglishUncut(kind))?.trim() ?? '';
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

  Future<String?> _composeEnglishUncut(CharacterSheetTheoryKind kind) async {
    // Open5e /sections/ использует конкретные slug'и (например, "abilities", "attacking"),
    // а не «логические» названия вроде "combat" или "equipment".
    final slug = switch (kind) {
      CharacterSheetTheoryKind.skills => 'abilities',
      CharacterSheetTheoryKind.attacks => 'attacking',
      CharacterSheetTheoryKind.magic => 'spellcasting',
      CharacterSheetTheoryKind.inventory => 'equipment-packs',
      CharacterSheetTheoryKind.battleStats => 'combat-sequence',
      CharacterSheetTheoryKind.savingThrows => 'saving-throws',
      CharacterSheetTheoryKind.conditions => 'conditions',
      // В Open5e нет отдельной секции "proficiency-bonus"; ближе всего — "leveling-up" + "abilities"
      CharacterSheetTheoryKind.proficiencyAndPassive => 'leveling-up',
    };
    try {
      if (kind == CharacterSheetTheoryKind.proficiencyAndPassive) {
        final levelingUp = await _open5e.getSectionDescriptionBySlug(slug);
        final abilities = await _open5e.getSectionDescriptionBySlug('abilities');
        final parts = <String>[
          if ((levelingUp ?? '').trim().isNotEmpty) levelingUp!.trim(),
          if ((abilities ?? '').trim().isNotEmpty) abilities!.trim(),
        ];
        return parts.isEmpty ? null : parts.join('\n\n');
      }

      final raw = await _open5e.getSectionDescriptionBySlug(slug);
      final t = raw?.trim();
      return (t != null && t.isNotEmpty) ? raw : null;
    } catch (_) {
      return null;
    }
  }
}

