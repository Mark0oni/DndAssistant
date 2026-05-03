import 'dart:math';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../../providers/character_provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/constants/character_constants.dart';
import '../../../core/constants/texts/app/character/character_editor_texts.dart';
import '../../../core/utils/dnd5e_point_buy.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../widgets/form_sections/basic_info_section.dart';
import '../widgets/form_sections/race_and_class_section.dart';
import '../widgets/ability_spread_points_banner_card.dart';
import '../widgets/form_sections/abilities_section.dart';
import '../theory/character_creation_theory_sheet.dart';
import '../theory/character_creation_theory_kind.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/widgets/app_surface.dart';
import '../widgets/dialogs/number_picker_dialog.dart';

enum _AbilitySpreadKind { pointBuy, standardArray, rolled }

class CharacterCreateEditScreen extends StatefulWidget {
  final Character? character;
  const CharacterCreateEditScreen({super.key, this.character});

  @override
  State<CharacterCreateEditScreen> createState() =>
      _CharacterCreateEditScreenState();
}

class _CharacterCreateEditScreenState extends State<CharacterCreateEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int _level = 1;

  String? _selectedRace;
  String? _selectedClass;
  String? _selectedBackground;
  String? _selectedAlignment;

  final Map<String, int> _abilityScoresRu = {
    AppStrings.strength: Dnd5ePointBuy.minScore,
    AppStrings.dexterity: Dnd5ePointBuy.minScore,
    AppStrings.constitution: Dnd5ePointBuy.minScore,
    AppStrings.intelligence: Dnd5ePointBuy.minScore,
    AppStrings.wisdom: Dnd5ePointBuy.minScore,
    AppStrings.charisma: Dnd5ePointBuy.minScore,
  };

  _AbilitySpreadKind _spreadKind = _AbilitySpreadKind.pointBuy;

  /// Снимок набора после пресета (стандарт / 4к6) — для счёта «не распределено»
  Map<String, int>? _flexBaseline;

  final List<int> _standardArray = [15, 14, 13, 12, 10, 8];

  static const hitDiceByClass = {
    AppStrings.classBarbarian: 'd12',
    AppStrings.fighterClassDefault: 'd10',
    AppStrings.classPaladin: 'd10',
    AppStrings.classRanger: 'd10',
    AppStrings.classBard: 'd8',
    AppStrings.classCleric: 'd8',
    AppStrings.classDruid: 'd8',
    AppStrings.classMonk: 'd8',
    AppStrings.classRogue: 'd8',
    AppStrings.classSorcerer: 'd6',
    AppStrings.classWarlock: 'd8',
    AppStrings.classWizard: 'd6',
  };

  @override
  void initState() {
    super.initState();

    final c = widget.character;
    if (c != null) {
      _nameController.text = c.name;
      _level = c.level.clamp(1, 20);
      _selectedRace = c.race;
      _selectedClass = c.characterClass;
      _selectedBackground = c.background;
      _selectedAlignment = c.alignment;

      final engToRus = {
        'str': AppStrings.strength,
        'dex': AppStrings.dexterity,
        'con': AppStrings.constitution,
        'int': AppStrings.intelligence,
        'wis': AppStrings.wisdom,
        'cha': AppStrings.charisma
      };
      c.abilityScores.forEach((eng, value) {
        final rus = engToRus[eng];
        if (rus != null) _abilityScoresRu[rus] = value.clamp(1, 20);
      });
      _spreadKind = _AbilitySpreadKind.rolled;
    } else {
      _selectedRace = AppStrings.racesRu.first;
      _selectedClass = AppStrings.classesRu.first;
      _selectedBackground = AppStrings.backgroundsRu.first;
      _selectedAlignment = AppStrings.alignmentsRu.first;
    }
  }

  void _roll4d6DropLowest() {
    final random = Random();
    final scores = <int>[];

    for (int i = 0; i < 6; i++) {
      final rolls = List.generate(4, (_) => 1 + random.nextInt(6));
      rolls.sort();
      scores.add(rolls.skip(1).reduce((a, b) => a + b));
    }
    scores.sort((a, b) => b.compareTo(a));

    setState(() {
      _spreadKind = _AbilitySpreadKind.rolled;
      final keys = _abilityScoresRu.keys.toList();
      for (int i = 0; i < 6; i++) {
        _abilityScoresRu[keys[i]] = scores[i].clamp(1, 20);
      }
      _flexBaseline = Map<String, int>.from(_abilityScoresRu);
    });
  }

  void _applyStandardArray() {
    setState(() {
      _spreadKind = _AbilitySpreadKind.standardArray;
      final keys = _abilityScoresRu.keys.toList();
      for (int i = 0; i < 6; i++) {
        _abilityScoresRu[keys[i]] = _standardArray[i];
      }
      _flexBaseline = Map<String, int>.from(_abilityScoresRu);
    });
  }

  static int _mapTotal(Map<String, int> map) =>
      map.values.fold<int>(0, (a, v) => a + v);

  void _resetToPointBuyBase() {
    setState(() {
      _spreadKind = _AbilitySpreadKind.pointBuy;
      _flexBaseline = null;
      for (final k in _abilityScoresRu.keys) {
        _abilityScoresRu[k] = Dnd5ePointBuy.minScore;
      }
    });
  }

  AbilitySpreadPointsBanner? _abilityPointsBanner() {
    if (widget.character != null) {
      if (_flexBaseline == null) return null;
      final diff =
          _mapTotal(_flexBaseline!) - _mapTotal(_abilityScoresRu);
      return AbilitySpreadPointsBanner(
        caption: CharacterEditorTexts.abilityBannerPresetCaption,
        value: diff < 0 ? 0 : diff,
      );
    }
    if (_spreadKind == _AbilitySpreadKind.pointBuy) {
      return AbilitySpreadPointsBanner(
        caption: CharacterEditorTexts.abilityBannerPhbCaption,
        value: Dnd5ePointBuy.pointsRemaining(_abilityScoresRu),
        denominator: Dnd5ePointBuy.poolPoints,
      );
    }
    if (_flexBaseline != null) {
      final diff =
          _mapTotal(_flexBaseline!) - _mapTotal(_abilityScoresRu);
      return AbilitySpreadPointsBanner(
        caption: CharacterEditorTexts.abilityBannerPresetCaption,
        value: diff < 0 ? 0 : diff,
      );
    }
    return null;
  }

  Future<void> _onAbilityRusPressed(String rus) async {
    final usePointBuy = widget.character == null &&
        _spreadKind == _AbilitySpreadKind.pointBuy;

    late final int minV;
    late final int maxV;
    late final String subtitle;

    if (usePointBuy) {
      final b = Dnd5ePointBuy.allowedBoundsForKey(rus, _abilityScoresRu);
      minV = b.min;
      maxV = b.max;
      final rem = Dnd5ePointBuy.pointsRemaining(_abilityScoresRu);
      subtitle =
          '${CharacterEditorTexts.abilityValueRangeSubtitle(minV, maxV)}\n'
          '${CharacterEditorTexts.pointBuyRemainingLabel(rem)}';
    } else if (_flexBaseline != null) {
      final sumB = _mapTotal(_flexBaseline!);
      final sumC = _mapTotal(_abilityScoresRu);
      final cur = _abilityScoresRu[rus] ??
          CharacterConstants.minAbilityScore;
      final others = sumC - cur;
      minV = Dnd5ePointBuy.minScore;
      var maxAllowed = sumB - others;
      if (maxAllowed > CharacterConstants.maxAbilityScore) {
        maxAllowed = CharacterConstants.maxAbilityScore;
      }
      if (maxAllowed < minV) {
        maxAllowed = minV;
      }
      maxV = maxAllowed;
      final unspent = sumB - sumC;
      subtitle =
          '${CharacterEditorTexts.abilityValueRangeSubtitle(minV, maxV)}\n'
          '${CharacterEditorTexts.flexPresetPointsRemainingLabel(unspent)}';
    } else {
      minV = CharacterConstants.minAbilityScore;
      maxV = CharacterConstants.maxAbilityScore;
      subtitle = CharacterEditorTexts.abilityValueRangeSubtitle(minV, maxV);
    }

    final current = (_abilityScoresRu[rus] ?? minV).clamp(minV, maxV);

    final res = await NumberPickerDialog.show(
      context: context,
      title: '${AppStrings.edit}: $rus',
      subtitle: subtitle,
      initial: current,
      min: minV,
      max: maxV,
    );
    if (res == null || !mounted) return;
    setState(() {
      _abilityScoresRu[rus] = res.clamp(minV, maxV);
    });
  }

  String _abilitiesSubtitleText() {
    if (widget.character != null) {
      return AppStrings.abilitiesSubtitleEditSaved;
    }
    switch (_spreadKind) {
      case _AbilitySpreadKind.pointBuy:
        return CharacterEditorTexts.pointBuyMethodHint;
      case _AbilitySpreadKind.standardArray:
      case _AbilitySpreadKind.rolled:
        return AppStrings.abilitiesSubtitle;
    }
  }

  int _modifier(int score) => ((score - 10) / 2).floor();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final rusToEng = {
      AppStrings.strength: 'str',
      AppStrings.dexterity: 'dex',
      AppStrings.constitution: 'con',
      AppStrings.intelligence: 'int',
      AppStrings.wisdom: 'wis',
      AppStrings.charisma: 'cha'
    };

    final engScores = <String, int>{};
    _abilityScoresRu
        .forEach((rus, value) => engScores[rusToEng[rus]!] = value.clamp(
              Dnd5ePointBuy.minScore,
              CharacterConstants.maxAbilityScore,
            ));

    final conMod = _modifier(
        engScores['con'] ?? CharacterConstants.defaultAbilityScores['con']!);
    final baseHp = CharacterConstants.defaultMaxHp + conMod;

    final cls = (_selectedClass ?? CharacterConstants.defaultCharacterClass);
    final hitDice =
        hitDiceByClass[cls] ?? CharacterConstants.defaultHitDiceType;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final character = Character(
      id: widget.character?.id,
      userId: widget.character?.userId ?? authProvider.userId,
      name: _nameController.text.trim(),
      level: _level.clamp(
        CharacterConstants.minLevel,
        CharacterConstants.maxLevel,
      ),
      experience:
          widget.character?.experience ?? CharacterConstants.defaultExperience,
      race: (_selectedRace ?? CharacterConstants.defaultRace),
      characterClass: cls,
      background: (_selectedBackground ?? CharacterConstants.defaultBackground),
      alignment: (_selectedAlignment ?? CharacterConstants.defaultAlignment),
      abilityScores: engScores,
      maxHp: widget.character?.maxHp ??
          baseHp
              .clamp(
                CharacterConstants.minHp,
                CharacterConstants.maxHp,
              )
              .toInt(),
      currentHp: widget.character?.currentHp ??
          baseHp.clamp(0, CharacterConstants.maxHp).toInt(),
      armorClass:
          widget.character?.armorClass ?? CharacterConstants.defaultArmorClass,
      speed: widget.character?.speed ?? CharacterConstants.defaultSpeed,
      hitDiceType: widget.character?.hitDiceType ?? hitDice,
      hitDiceUsed: widget.character?.hitDiceUsed ??
          CharacterConstants.defaultHitDiceUsed,
      savingThrows: widget.character?.savingThrows ?? {},
      skills: widget.character?.skills ?? {},
      expertiseSkills: widget.character?.expertiseSkills ?? {},
      conditions: widget.character?.conditions ?? const [],
      attacks: widget.character?.attacks ?? const [],
      currency:
          widget.character?.currency ?? CharacterConstants.defaultCurrency,
      knownSpells: widget.character?.knownSpells ?? const [],
      spellSlots: widget.character?.spellSlots ?? const {},
      spellcastingAbility: widget.character?.spellcastingAbility,
      equipment: widget.character?.equipment ?? const [],
      deathSaveSuccess: widget.character?.deathSaveSuccess ??
          CharacterConstants.defaultDeathSaveSuccess,
      deathSaveFail: widget.character?.deathSaveFail ??
          CharacterConstants.defaultDeathSaveFail,
      portraitUrl: widget.character?.portraitUrl,
      isFavorite: widget.character?.isFavorite ?? false,
      createdAt: widget.character?.createdAt,
      updatedAt: widget.character?.updatedAt,
    );

    final provider = Provider.of<CharacterProvider>(context, listen: false);
    try {
      final bool ok;
      if (widget.character == null) {
        ok = await provider.add(character);
      } else {
        ok = await provider.update(character);
      }
      if (!mounted) return;
      if (!ok) {
        final err = provider.error;
        context.showAppToast(
          err != null && err.isNotEmpty
              ? '${AppStrings.saveErrorPrefix} $err'
              : AppStrings.saveErrorPrefix,
          kind: AppToastKind.error,
        );
        return;
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(
        '${AppStrings.saveErrorPrefix} ${ErrorHandler.message(e)}',
        kind: AppToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;

    // Создание персонажа доступно любому пользователю с ролью игрока,
    // в том числе при комбинации ролей мастер и игрок одновременно
    if (!auth.isPlayer) {
      return Scaffold(
        appBar: AppBar(
          title: const MarqueeText(text: AppStrings.unavailableTitle),
        ),
        body: Center(
          child: Padding(
            padding: AppSpacing.screen,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block, size: 80, color: AppStyles.greyShade(400)),
                AppSpacing.gap16,
                Text(
                  AppStrings.characterCreationOnlyForPlayers,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppStyles.text(isDark),
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: MarqueeText(
          text: widget.character == null
              ? AppStrings.newCharacter
              : AppStrings.editCharacter,
        ),
        leading: IconButton(
          icon: const Icon(AppStyles.navigationBackIcon),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.character == null) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionToolbar(
                        isDark: isDark,
                        title: AppStrings.characterCreationQuickBannerTitle,
                        subtitle:
                            AppStrings.characterCreationQuickBannerSubtitle,
                        icon: Icons.auto_fix_high_rounded,
                        accentColor: AppStyles.sectionLeadIconTint(isDark),
                      ),
                      AppSpacing.gap8,
                      AppSurface(
                        isDark: isDark,
                        variant: AppSurfaceVariant.card,
                        padding: AppStyles.paddingLarge,
                        child: Text(
                          AppStrings.characterCreationQuickBannerBody,
                          style: AppStyles.body(isDark).copyWith(
                            color: AppStyles.textSecondary(isDark),
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gap20,
                ],
                BasicInfoSection(
                  nameController: _nameController,
                  level: _level,
                  onLevelChanged: (v) => setState(() => _level = v),
                  isDark: isDark,
                  onTheoryHelp: () => CharacterCreationTheorySheet.show(
                    context,
                    kind: CharacterCreationTheoryKind.basicInfo,
                  ),
                ),
                AppSpacing.gap20,
                RaceAndClassSection(
                  selectedRace: _selectedRace,
                  selectedClass: _selectedClass,
                  selectedBackground: _selectedBackground,
                  selectedAlignment: _selectedAlignment,
                  races: AppStrings.racesRu,
                  classes: AppStrings.classesRu,
                  backgrounds: AppStrings.backgroundsRu,
                  alignments: AppStrings.alignmentsRu,
                  onRaceChanged: (v) => setState(() => _selectedRace = v),
                  onClassChanged: (v) => setState(() => _selectedClass = v),
                  onBackgroundChanged: (v) =>
                      setState(() => _selectedBackground = v),
                  onAlignmentChanged: (v) =>
                      setState(() => _selectedAlignment = v),
                  isDark: isDark,
                  onTheoryHelp: () => CharacterCreationTheorySheet.show(
                    context,
                    kind: CharacterCreationTheoryKind.raceAndClass,
                    selectedClassRu: _selectedClass,
                  ),
                ),
                AppSpacing.gap20,
                AbilitiesSection(
                  abilityScores: _abilityScoresRu,
                  subtitleText: _abilitiesSubtitleText(),
                  pointsBanner: _abilityPointsBanner(),
                  onApplyStandardArray: _applyStandardArray,
                  onRoll4d6: _roll4d6DropLowest,
                  onAbilityTileTap: _onAbilityRusPressed,
                  onResetToPointBuyBase:
                      widget.character == null ? _resetToPointBuyBase : null,
                  isDark: isDark,
                  onTheoryHelp: () => CharacterCreationTheorySheet.show(
                    context,
                    kind: CharacterCreationTheoryKind.abilities,
                  ),
                ),
                AppSpacing.gap20,
                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.formPrimaryButtonHeight,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: Theme.of(context).elevatedButtonTheme.style,
                    child: Text(
                      widget.character == null
                          ? AppStrings.createCharacter
                          : AppStrings.save,
                      style: AppStyles.button(isDark),
                    ),
                  ),
                ),
                AppSpacing.gap20,
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}
