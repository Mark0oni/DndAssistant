import 'dart:math';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../../providers/character_provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../core/constants/character_constants.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../widgets/form_sections/basic_info_section.dart';
import '../widgets/form_sections/race_and_class_section.dart';
import '../widgets/form_sections/abilities_section.dart';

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

  int _level = 1;

  String? _selectedRace;
  String? _selectedClass;
  String? _selectedBackground;
  String? _selectedAlignment;

  final Map<String, int> _abilityScoresRu = {
    'Сила': 10,
    'Ловкость': 10,
    'Телосложение': 10,
    'Интеллект': 10,
    'Мудрость': 10,
    'Харизма': 10,
  };

  // ignore: unused_field
  bool _useStandardArray = true;
  final List<int> _standardArray = [15, 14, 13, 12, 10, 8];

  static const racesRu = [
    'Человек',
    'Эльф',
    'Дворф',
    'Полурослик',
    'Гном',
    'Драконорождённый',
    'Полуэльф',
    'Полуорк',
    'Тифлинг',
  ];

  static const classesRu = [
    'Варвар',
    'Бард',
    'Жрец',
    'Друид',
    'Воин',
    'Монах',
    'Паладин',
    'Следопыт',
    'Плут',
    'Чародей',
    'Колдун',
    'Волшебник',
  ];

  static const backgroundsRu = [
    '—',
    'Аколит',
    'Преступник',
    'Народный герой',
    'Благородный',
    'Чужеземец',
    'Мудрец',
    'Солдат',
    'Бродяга',
  ];

  static const alignmentsRu = [
    '—',
    'Законопослушный добрый',
    'Нейтральный добрый',
    'Хаотичный добрый',
    'Законопослушный нейтральный',
    'Истинно нейтральный',
    'Хаотичный нейтральный',
    'Законопослушный злой',
    'Нейтральный злой',
    'Хаотичный злой',
  ];

  static const hitDiceByClass = {
    'Варвар': 'd12',
    'Воин': 'd10',
    'Паладин': 'd10',
    'Следопыт': 'd10',
    'Бард': 'd8',
    'Жрец': 'd8',
    'Друид': 'd8',
    'Монах': 'd8',
    'Плут': 'd8',
    'Чародей': 'd6',
    'Колдун': 'd8',
    'Волшебник': 'd6',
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
        'str': 'Сила',
        'dex': 'Ловкость',
        'con': 'Телосложение',
        'int': 'Интеллект',
        'wis': 'Мудрость',
        'cha': 'Харизма'
      };
      c.abilityScores.forEach((eng, value) {
        final rus = engToRus[eng];
        if (rus != null) _abilityScoresRu[rus] = value.clamp(1, 20);
      });
    } else {
      _selectedRace = racesRu.first;
      _selectedClass = classesRu.first;
      _selectedBackground = backgroundsRu.first;
      _selectedAlignment = alignmentsRu.first;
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
      _useStandardArray = false;
      final keys = _abilityScoresRu.keys.toList();
      for (int i = 0; i < 6; i++) {
        _abilityScoresRu[keys[i]] = scores[i].clamp(1, 20);
      }
    });
  }

  void _applyStandardArray() {
    setState(() {
      _useStandardArray = true;
      final keys = _abilityScoresRu.keys.toList();
      for (int i = 0; i < 6; i++) {
        _abilityScoresRu[keys[i]] = _standardArray[i];
      }
    });
  }

  int _modifier(int score) => ((score - 10) / 2).floor();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final rusToEng = {
      'Сила': 'str',
      'Ловкость': 'dex',
      'Телосложение': 'con',
      'Интеллект': 'int',
      'Мудрость': 'wis',
      'Харизма': 'cha'
    };

    final engScores = <String, int>{};
    _abilityScoresRu
        .forEach((rus, value) => engScores[rusToEng[rus]!] = value.clamp(
              CharacterConstants.minAbilityScore,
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

    // Создание персонажей доступно всем пользователям с ролью "Игрок"
    // (включая мультироль "Мастер + Игрок").
    if (!auth.isPlayer) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.unavailableTitle)),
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
                AppSpacing.gap8,
                Text(
                  AppStrings.masterCreatesNpc,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppStyles.textSecondary(isDark),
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
        title: Text(
          widget.character == null ? AppStrings.newCharacter : AppStrings.editCharacter,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BasicInfoSection(
                  nameController: _nameController,
                  level: _level,
                  onLevelChanged: (v) => setState(() => _level = v),
                  isDark: isDark,
                ),
                AppSpacing.gap20,
                RaceAndClassSection(
                  selectedRace: _selectedRace,
                  selectedClass: _selectedClass,
                  selectedBackground: _selectedBackground,
                  selectedAlignment: _selectedAlignment,
                  races: racesRu,
                  classes: classesRu,
                  backgrounds: backgroundsRu,
                  alignments: alignmentsRu,
                  onRaceChanged: (v) => setState(() => _selectedRace = v),
                  onClassChanged: (v) => setState(() => _selectedClass = v),
                  onBackgroundChanged: (v) =>
                      setState(() => _selectedBackground = v),
                  onAlignmentChanged: (v) =>
                      setState(() => _selectedAlignment = v),
                  isDark: isDark,
                ),
                AppSpacing.gap20,
                AbilitiesSection(
                  abilityScores: _abilityScoresRu,
                  onApplyStandardArray: _applyStandardArray,
                  onRoll4d6: _roll4d6DropLowest,
                  onAbilityChanged: (name, newValue) {
                    setState(() {
                      _abilityScoresRu[name] = newValue;
                    });
                  },
                  isDark: isDark,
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
    _nameController.dispose();
    super.dispose();
  }
}
