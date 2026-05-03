import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/character_provider.dart';
import '../../../domain/models/character/character_model.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/texts/app/character/character_editor_texts.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/utils/character_calculations.dart';
import '../../../core/constants/character_constants.dart';
import '../../../core/utils/dnd5e_point_buy.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/widgets/scroll_to_top_button.dart';
import '../widgets/ability_spread_points_banner_card.dart';
import '../widgets/character_overview_tab.dart';
import '../widgets/character_skills_tab.dart';
import '../widgets/character_attacks_tab.dart';
import '../widgets/character_spells_tab.dart';
import '../widgets/character_inventory_tab.dart';
import '../widgets/dialogs/number_picker_dialog.dart';
import '../widgets/dialogs/edit_skill_dialog.dart';
import '../widgets/dialogs/edit_spell_slot_dialog.dart';
import '../widgets/dialogs/edit_attack_dialog.dart';
import '../widgets/dialogs/edit_currency_dialog.dart';
import '../widgets/dialogs/add_equipment_dialog.dart';
import '../theory/character_creation_theory_help_button.dart';
import '../theory/character_creation_theory_kind.dart';
import '../theory/character_creation_theory_sheet.dart';
import '../theory/character_sheet_theory_kind.dart';
import '../theory/character_sheet_theory_sheet.dart';

class CharacterSheetScreen extends StatefulWidget {
  final Character character;
  final bool readOnly; // Режим только просмотра (для чужих персонажей)
  const CharacterSheetScreen({
    super.key,
    required this.character,
    this.readOnly = false,
  });

  @override
  State<CharacterSheetScreen> createState() => _CharacterSheetScreenState();
}

class _CharacterSheetScreenState extends State<CharacterSheetScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final ScrollController _scrollController = ScrollController();
  late Character _c;
  late Map<String, int> _abilityScoreBaseline;

  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _c = widget.character;
    // Бейзлайн для «свободных очков»: фиксируем при открытии экрана, чтобы
    // уменьшение/возврат значений работало как «пул» внутри текущей сессии редактирования
    _abilityScoreBaseline = _normalizedAbilityScores(widget.character).map(
      (k, v) => MapEntry(k, v.clamp(Dnd5ePointBuy.minScore, CharacterConstants.maxAbilityScore)),
    );
    _tab = TabController(length: 6, vsync: this);
  }

  static const List<String> _abilityKeys = [
    'str',
    'dex',
    'con',
    'int',
    'wis',
    'cha',
  ];

  Map<String, int> _normalizedAbilityScores(Character c) {
    return {
      for (final k in _abilityKeys) k: CharacterCalculations.abilityScore(c, k),
    };
  }

  int _totalAbilityPointsFromMap(Map<String, int> scores) {
    return _abilityKeys.fold<int>(
      0,
      (sum, k) =>
          sum +
          (scores[k] ?? 10).clamp(
            Dnd5ePointBuy.minScore,
            CharacterConstants.maxAbilityScore,
          ),
    );
  }

  bool get _isReadOnly => widget.readOnly;

  @override
  void dispose() {
    _scrollController.dispose();
    _tab.dispose();
    super.dispose();
  }

  Future<void> _persist(Character updated) async {
    if (_isReadOnly) return;
    final prev = _c;
    setState(() {
      _c = updated;
    });
    final ok = await Provider.of<CharacterProvider>(context, listen: false)
        .update(updated);
    if (!mounted) return;
    if (ok) {
      setState(() {
        _dirty = true;
      });
      return;
    }
    setState(() {
      _c = prev;
    });
    context.showAppToast(
      AppStrings.error,
      kind: AppToastKind.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;
    final sumB = _totalAbilityPointsFromMap(_abilityScoreBaseline);
    final sumC = _totalAbilityPointsFromMap(_normalizedAbilityScores(_c));
    final abilitySpreadRemaining = sumB - sumC;
    final abilitySpreadBanner = _isReadOnly
        ? null
        : AbilitySpreadPointsBanner(
            caption: CharacterEditorTexts.abilityBannerPresetCaption,
            value: abilitySpreadRemaining < 0 ? 0 : abilitySpreadRemaining,
          );

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _dirty);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: MarqueeText(text: _c.name),
          leading: IconButton(
            icon: const Icon(AppStyles.navigationBackIcon),
            onPressed: () => Navigator.pop(context, _dirty),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CharacterOverviewTab(
                  character: _c,
                  isDark: isDark,
                  readOnly: _isReadOnly,
                  onEditAbility: _editAbility,
                  onEditArmorClass: _editArmorClass,
                  onEditSpeed: _editSpeed,
                  onEditHp: _editHp,
                  onEditHitDice: _editHitDice,
                  onToggleSaveProf: _toggleSaveProf,
                  onToggleCondition: _toggleCondition,
                  abilitySpreadBanner: abilitySpreadBanner,
                  onTheoryAbilities: () => CharacterCreationTheorySheet.show(
                    context,
                    kind: CharacterCreationTheoryKind.abilities,
                    selectedClassRu: null,
                  ),
                  onTheoryBattleStats: () => CharacterSheetTheorySheet.show(
                    context,
                    kind: CharacterSheetTheoryKind.battleStats,
                  ),
                  onTheorySavingThrows: () => CharacterSheetTheorySheet.show(
                    context,
                    kind: CharacterSheetTheoryKind.savingThrows,
                  ),
                  onTheoryConditions: () => CharacterSheetTheorySheet.show(
                    context,
                    kind: CharacterSheetTheoryKind.conditions,
                  ),
                  onTheoryProficiencyPassive: () =>
                      CharacterSheetTheorySheet.show(
                    context,
                    kind: CharacterSheetTheoryKind.proficiencyAndPassive,
                  ),
                ),
                  AppSpacing.gap20,
                  SectionToolbar(
                    title: AppStrings.skills,
                    subtitle: AppStrings.skillsSubtitle,
                    icon: Icons.psychology,
                    isDark: isDark,
                    headingAction: CharacterCreationTheoryHelpButton(
                      onPressed: () => CharacterSheetTheorySheet.show(
                        context,
                        kind: CharacterSheetTheoryKind.skills,
                      ),
                      tooltipLabel:
                          AppStrings.characterSheetTheoryHelpTooltipSkills,
                      isDark: isDark,
                    ),
                  ),
                  AppSpacing.gap12,
                  CharacterSkillsTab(
                    character: _c,
                    isDark: isDark,
                    readOnly: _isReadOnly,
                    onEditSkill: _editSkill,
                  ),
                  AppSpacing.gap20,
                  SectionToolbar(
                    title: AppStrings.attacks,
                    subtitle: AppStrings.attacksSubtitle,
                    icon: Icons.sports_martial_arts,
                    isDark: isDark,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CharacterCreationTheoryHelpButton(
                          onPressed: () => CharacterSheetTheorySheet.show(
                            context,
                            kind: CharacterSheetTheoryKind.attacks,
                          ),
                          tooltipLabel: AppStrings
                              .characterSheetTheoryHelpTooltipAttacks,
                          isDark: isDark,
                        ),
                        if (!_isReadOnly) ...[
                          AppSpacing.w8,
                          FantasyIconButton(
                            icon: Icons.add,
                            onPressed: _addAttack,
                            tooltip: AppStrings.add,
                            isDark: isDark,
                          ),
                        ],
                      ],
                    ),
                  ),
                  AppSpacing.gap12,
                  CharacterAttacksTab(
                    character: _c,
                    isDark: isDark,
                    readOnly: _isReadOnly,
                    onAddAttack: _addAttack,
                    onAttackMenu: _attackMenu,
                  ),
                  AppSpacing.gap20,
                  SectionToolbar(
                    title: AppStrings.magic,
                    subtitle: AppStrings.magicSubtitle,
                    icon: Icons.auto_awesome,
                    isDark: isDark,
                    headingAction: CharacterCreationTheoryHelpButton(
                      onPressed: () => CharacterSheetTheorySheet.show(
                        context,
                        kind: CharacterSheetTheoryKind.magic,
                      ),
                      tooltipLabel:
                          AppStrings.characterSheetTheoryHelpTooltipMagic,
                      isDark: isDark,
                    ),
                  ),
                  AppSpacing.gap12,
                  CharacterSpellsTab(
                    character: _c,
                    isDark: isDark,
                    readOnly: _isReadOnly,
                    onSpellcastingAbilityChanged: (v) =>
                        _persist(_c.copyWith(spellcastingAbility: v)),
                    onEditSpellSlot: _editSpellSlot,
                  ),
                  AppSpacing.gap20,
                  SectionToolbar(
                    title: AppStrings.inventory,
                    subtitle: AppStrings.inventorySubtitle,
                    icon: Icons.backpack,
                    isDark: isDark,
                    headingAction: CharacterCreationTheoryHelpButton(
                      onPressed: () => CharacterSheetTheorySheet.show(
                        context,
                        kind: CharacterSheetTheoryKind.inventory,
                      ),
                      tooltipLabel: AppStrings
                          .characterSheetTheoryHelpTooltipInventory,
                      isDark: isDark,
                    ),
                    trailing: _isReadOnly
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FantasyIconButton(
                                icon: Icons.add_card,
                                onPressed: _editCurrency,
                                tooltip: AppStrings.addMoney,
                                isDark: isDark,
                              ),
                              AppSpacing.w8,
                              FantasyIconButton(
                                icon: Icons.add,
                                onPressed: _addEquipment,
                                tooltip: AppStrings.addItem,
                                isDark: isDark,
                              ),
                            ],
                          ),
                  ),
                  AppSpacing.gap12,
                  CharacterInventoryTab(
                    character: _c,
                    isDark: isDark,
                    readOnly: _isReadOnly,
                    onEditCurrency: _editCurrency,
                    onAddEquipment: _addEquipment,
                    onRemoveEquipment: _removeEquipment,
                    onEquipmentMenu: _equipmentMenu,
                  ),
              ],
            ),
          ),
        ),
        floatingActionButton: ScrollToTopButton(
          controller: _scrollController,
          isDark: isDark,
        ),
      ),
    );
  }

  // Старые методы виджетов удалены - теперь используются виджеты из widgets/character/
  // Удалено: _overview, _skillsTab, _attacksTab, _spellsTab, _inventoryTab, _card, _statTile, _slotsGrid, _moneyTile

  // Методы редактирования (остаются, так как используются в новых виджетах)
  Future<void> _editAbility(String ability) async {
    if (_isReadOnly) return;
    final currentNormalized = _normalizedAbilityScores(_c);
    final sumB = _totalAbilityPointsFromMap(_abilityScoreBaseline);
    final sumC = _totalAbilityPointsFromMap(currentNormalized);
    final current = CharacterCalculations.abilityScore(_c, ability);
    final others = sumC - current;
    final minV = Dnd5ePointBuy.minScore;
    var maxAllowed = sumB - others;
    if (maxAllowed > CharacterConstants.maxAbilityScore) {
      maxAllowed = CharacterConstants.maxAbilityScore;
    }
    if (maxAllowed < minV) {
      maxAllowed = minV;
    }
    final maxV = maxAllowed;
    final unspent = sumB - sumC;
    final subtitle =
        '${CharacterEditorTexts.abilityValueRangeSubtitle(minV, maxV)}\n'
        '${CharacterEditorTexts.flexPresetPointsRemainingLabel(unspent)}';

    final res = await NumberPickerDialog.show(
      context: context,
      title:
          '${AppStrings.edit}: ${CharacterConstants.abilityNames[ability] ?? ''}',
      subtitle: subtitle,
      initial: current.clamp(minV, maxV),
      min: minV,
      max: maxV,
    );
    if (res == null) return;

    final newScores = Map<String, int>.from(currentNormalized);
    newScores[ability] = res.clamp(minV, maxV);
    await _persist(_c.copyWith(abilityScores: newScores));
  }

  Future<void> _toggleSaveProf(String ability) async {
    final map = Map<String, bool>.from(_c.savingThrows);
    map[ability] = !(map[ability] == true);
    await _persist(_c.copyWith(savingThrows: map));
  }

  Future<void> _toggleCondition(String cnd) async {
    final list = List<String>.from(_c.conditions);
    if (list.contains(cnd)) {
      list.remove(cnd);
    } else {
      list.add(cnd);
    }
    await _persist(_c.copyWith(conditions: list));
  }

  Future<void> _editSkill(String skill) async {
    await EditSkillDialog.show(
      context: context,
      character: _c,
      skill: skill,
      onSave: _persist,
    );
  }

  Future<void> _editHp() async {
    final max = await NumberPickerDialog.show(
      context: context,
      title: AppStrings.maxHp,
      subtitle: '1–999',
      initial: _c.maxHp,
      min: 1,
      max: 999,
    );
    if (max == null) return;

    final cur = await NumberPickerDialog.show(
      context: context,
      title: AppStrings.currentHp,
      subtitle: '0–$max',
      initial: _c.currentHp.clamp(0, max),
      min: 0,
      max: max,
    );
    if (cur == null) return;

    await _persist(_c.copyWith(maxHp: max, currentHp: cur));
  }

  Future<void> _editArmorClass() async {
    final ac = await NumberPickerDialog.show(
      context: context,
      title: AppStrings.armorClassFull,
      subtitle: '1–50',
      initial: _c.armorClass,
      min: 1,
      max: 50,
    );
    if (ac == null) return;
    await _persist(_c.copyWith(armorClass: ac));
  }

  Future<void> _editSpeed() async {
    final sp = await NumberPickerDialog.show(
      context: context,
      title: AppStrings.speed,
      subtitle: '0–200',
      initial: _c.speed,
      min: 0,
      max: 200,
    );
    if (sp == null) return;
    await _persist(_c.copyWith(speed: sp));
  }

  Future<void> _editHitDice() async {
    final used = await NumberPickerDialog.show(
      context: context,
      title: AppStrings.hitDiceUsed,
      subtitle: '0–${_c.level}',
      initial: _c.hitDiceUsed.clamp(0, _c.level),
      min: 0,
      max: _c.level,
    );
    if (used == null) return;
    await _persist(_c.copyWith(hitDiceUsed: used));
  }

  Future<void> _editSpellSlot(int level) async {
    await EditSpellSlotDialog.show(
      context: context,
      character: _c,
      level: level,
      onSave: _persist,
    );
  }

  Future<void> _addAttack() async {
    final attack = await EditAttackDialog.show(context: context);
    if (attack == null) return;
    final list = List<Map<String, dynamic>>.from(_c.attacks)..add(attack);
    await _persist(_c.copyWith(attacks: list));
  }

  Future<void> _attackMenu(int idx) async {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;
    final deleteHue = AppStyles.destructiveControlColor(isDark);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text(AppStrings.edit),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: Icon(Icons.delete, color: deleteHue),
              title: Text(
                AppStrings.deleteAction,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: deleteHue,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );

    if (action == 'delete') {
      final list = List<Map<String, dynamic>>.from(_c.attacks)..removeAt(idx);
      await _persist(_c.copyWith(attacks: list));
    } else if (action == 'edit') {
      final updated = await EditAttackDialog.show(
        context: context,
        initial: _c.attacks[idx],
      );
      if (updated == null) return;
      final list = List<Map<String, dynamic>>.from(_c.attacks);
      list[idx] = updated;
      await _persist(_c.copyWith(attacks: list));
    }
  }

  Future<void> _editCurrency() async {
    final result = await EditCurrencyDialog.show(
      context: context,
      character: _c,
    );
    if (result == null) return;
    await _persist(_c.copyWith(currency: result));
  }

  Future<void> _addEquipment() async {
    final name = await AddEquipmentDialog.show(context: context);
    if (name == null || name.isEmpty) return;
    final list = List<String>.from(_c.equipment)..add(name);
    await _persist(_c.copyWith(equipment: list));
  }

  Future<void> _editEquipment(int index) async {
    final currentName = _c.equipment[index];
    final name = await AddEquipmentDialog.show(
      context: context,
      initialName: currentName,
      title: AppStrings.edit,
      confirmLabel: AppStrings.save,
    );
    if (name == null || name.isEmpty) return;
    final list = List<String>.from(_c.equipment);
    list[index] = name;
    await _persist(_c.copyWith(equipment: list));
  }

  Future<void> _equipmentMenu(int index) async {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;
    final deleteHue = AppStyles.destructiveControlColor(isDark);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text(AppStrings.edit),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: Icon(Icons.delete, color: deleteHue),
              title: Text(
                AppStrings.deleteAction,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: deleteHue,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );

    if (action == 'edit') {
      await _editEquipment(index);
    } else if (action == 'delete') {
      await _removeEquipment(index);
    }
  }

  Future<void> _removeEquipment(int index) async {
    final list = List<String>.from(_c.equipment)..removeAt(index);
    await _persist(_c.copyWith(equipment: list));
  }
}
