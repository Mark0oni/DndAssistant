import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../services/open5e_service.dart';

/// Диалог добавления NPC/монстра в сессию
class AddParticipantDialog extends StatefulWidget {
  final int sessionId;
  final VoidCallback onAdded;

  const AddParticipantDialog({
    super.key,
    required this.sessionId,
    required this.onAdded,
  });

  @override
  State<AddParticipantDialog> createState() => _AddParticipantDialogState();
}

class _AddParticipantDialogState extends State<AddParticipantDialog> {
  final _open5e = Open5eService();

  String _selectedType = 'npc'; // 'npc' | 'monster'

  final _nameController = TextEditingController();

  bool _isLoadingMonsters = false;
  List<ReferenceItem> _monsterResults = const [];
  ReferenceItem? _selectedMonster;

  int _hp = 10;
  int _ac = 10;
  int _initiative = 0;
  bool _isAdding = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (_selectedType == 'monster') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadMonsters();
      });
    }
  }

  void _setType(String type) {
    if (_selectedType == type) return;
    setState(() {
      _selectedType = type;
      _selectedMonster = null;
      _monsterResults = const [];
      _nameController.text = '';
      _hp = 10;
      _ac = 10;
      _initiative = 0;
    });

    if (type == 'monster') {
      _loadMonsters();
    }
  }

  Future<void> _loadMonsters() async {
    if (_selectedType != 'monster') return;

    setState(() => _isLoadingMonsters = true);
    try {
      final resp = await _open5e.getMonsters();
      if (!mounted) return;
      setState(() {
        _monsterResults = resp.results;
      });
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingMonsters = false);
      }
    }
  }

  void _selectMonster(ReferenceItem? monster) {
    if (monster == null) {
      setState(() {
        _selectedMonster = null;
        _nameController.text = '';
        _hp = 10;
        _ac = 10;
      });
      return;
    }

    final hp = monster.getInt('hitPoints');
    final ac = monster.getInt('armorClass');
    setState(() {
      _selectedMonster = monster;
      _nameController.text = monster.name;
      _hp = (hp ?? 10).clamp(1, 999);
      _ac = (ac ?? 10).clamp(1, 50);
    });
  }

  Future<void> _addParticipant() async {
    if (_isAdding) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      context.showAppToast(
        AppStrings.enterName,
        kind: AppToastKind.error,
      );
      return;
    }

    setState(() => _isAdding = true);

    try {
      final provider = context.read<SessionProvider>();
      await provider.addParticipant(
        sessionId: widget.sessionId,
        role: _selectedType,
        name: name,
        hp: _hp,
        ac: _ac,
        initiative: _initiative,
      );
      if (!mounted) return;
      widget.onAdded();
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(
        ErrorHandler.message(e),
        kind: AppToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return AppDialog(
      title: AppStrings.addParticipantTitle,
      subtitle: 'Добавьте NPC или монстра из Open5e',
      icon: Icons.add,
      isDark: isDark,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'npc',
                            label: Text(AppStrings.npc),
                            icon: Icon(Icons.face),
                          ),
                          ButtonSegment(
                            value: 'monster',
                            label: Text(AppStrings.monster),
                            icon: Icon(Icons.pets),
                          ),
                        ],
                        selected: {_selectedType},
                        onSelectionChanged: (s) => _setType(s.first),
                      ),
                      AppStyles.spacingHeightXLarge,
                      if (_selectedType == 'monster') ...[
                        if (_isLoadingMonsters)
                          Container(
                            padding: AppSpacing.dialog,
                            decoration: BoxDecoration(
                              borderRadius: AppRadii.smallRadius,
                              border: Border.all(
                                color: AppStyles.primaryAccent(isDark).withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (_monsterResults.isNotEmpty)
                          DropdownButtonFormField<ReferenceItem>(
                            value: _selectedMonster,
                            isExpanded: true,
                            menuMaxHeight: 300,
                            decoration:
                                AppStyles.inputDecoration(isDark).copyWith(
                              labelText: 'Выберите монстра',
                              hintText: 'Выберите монстра из списка',
                              prefixIcon: const Icon(Icons.pets),
                            ),
                            selectedItemBuilder: (context) {
                              return _monsterResults.map((monster) {
                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    monster.name,
                                    style: AppStyles.body(isDark).copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList();
                            },
                            items: _monsterResults.map((monster) {
                              return DropdownMenuItem<ReferenceItem>(
                                value: monster,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 48,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        monster.name,
                                        style: AppStyles.body(isDark).copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (monster.description.isNotEmpty) ...[
                                        AppSpacing.gap4,
                                        Text(
                                          monster.description,
                                          style: AppStyles.bodySmall(isDark)
                                              .copyWith(
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: _selectMonster,
                          )
                        else
                          Container(
                            padding: AppSpacing.medium,
                            decoration: BoxDecoration(
                              borderRadius: AppRadii.smallRadius,
                              border: Border.all(
                                color: AppStyles.error.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              'Не удалось загрузить монстров',
                              style: AppStyles.bodySmall(isDark),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        AppStyles.spacingHeightXLarge,
                      ],
                      TextField(
                        controller: _nameController,
                        enabled: !_isAdding,
                        decoration: AppStyles.inputDecoration(isDark).copyWith(
                          labelText: _selectedType == 'npc'
                              ? AppStrings.npcName
                              : AppStrings.monster,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                      AppStyles.spacingHeightXLarge,
                      AppSurface(
                        isDark: isDark,
                        variant: AppSurfaceVariant.card,
                        padding: AppStyles.paddingLarge,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _StatTile(
                                    label: AppStrings.hp,
                                    value: '$_hp',
                                    icon: Icons.favorite_border,
                                    isDark: isDark,
                                    onTap: () => _showNumberPicker(
                                      context,
                                      'ХП',
                                      _hp,
                                      1,
                                      999,
                                      (value) => setState(() => _hp = value),
                                    ),
                                  ),
                                ),
                                AppSpacing.w10,
                                Expanded(
                                  child: _StatTile(
                                    label: AppStrings.ac,
                                    value: '$_ac',
                                    icon: Icons.shield_outlined,
                                    isDark: isDark,
                                    onTap: () => _showNumberPicker(
                                      context,
                                      'КД',
                                      _ac,
                                      1,
                                      50,
                                      (value) => setState(() => _ac = value),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            AppSpacing.gap10,
                            Row(
                              children: [
                                Expanded(
                                  child: _StatTile(
                                    label: AppStrings.initiative,
                                    value: '$_initiative',
                                    icon: Icons.flash_on,
                                    isDark: isDark,
                                    onTap: () => _showNumberPicker(
                                      context,
                                      'Инициатива',
                                      _initiative,
                                      0,
                                      30,
                                      (value) =>
                                          setState(() => _initiative = value),
                                    ),
                                  ),
                                ),
                                AppSpacing.w10,
                                const Expanded(
                                  child: SizedBox(), // Пустое место
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_isAdding)
                        const Padding(
                          padding: AppSpacing.padTop16,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppStrings.cancel,
                onPressed: _isAdding ? null : () => Navigator.pop(context),
                type: AppButtonType.secondaryOutlined,
                size: AppButtonSize.compact,
              ),
            ),
            AppSpacing.w12,
            Expanded(
              child: AppButton(
                label: AppStrings.add,
                onPressed: _addParticipant,
                isLoading: _isAdding,
                size: AppButtonSize.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showNumberPicker(
    BuildContext context,
    String title,
    int currentValue,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final isDark =
            Provider.of<ThemeProvider>(dialogContext, listen: false).isDark;
        int localValue = currentValue;

        return AppDialog(
          title: title,
          subtitle: AppStrings.numericPickerSubtitle,
          icon: Icons.tune,
          isDark: isDark,
          showClose: true,
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueDisplay(
                    value: '$localValue',
                    color: AppStyles.primaryAccent(isDark),
                    isDark: isDark,
                  ),
                  AppStyles.spacingHeightXXLarge,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GradientIconButton(
                        icon: Icons.remove_circle_outline,
                        color: AppStyles.destructiveControlColor(isDark),
                        isDark: isDark,
                        onPressed: localValue > min
                            ? () {
                                localValue =
                                    (localValue - 1).clamp(min, max);
                                setDialogState(() {});
                                onChanged(localValue);
                              }
                            : null,
                      ),
                      AppStyles.spacingWidthXXLarge,
                      GradientIconButton(
                        icon: Icons.add_circle_outline,
                        color: AppStyles.success,
                        isDark: isDark,
                        onPressed: localValue < max
                            ? () {
                                localValue =
                                    (localValue + 1).clamp(min, max);
                                setDialogState(() {});
                                onChanged(localValue);
                              }
                            : null,
                      ),
                    ],
                  ),
                  AppStyles.spacingMedium,
                  Text(
                    'Диапазон: $min - $max',
                    style: AppStyles.bodySmall(isDark),
                  ),
                ],
              );
            },
          ),
          actions: [
            AppButton(
              onPressed: () => Navigator.pop(dialogContext),
              label: AppStrings.dialogDone,
              type: AppButtonType.secondaryOutlined,
              size: AppButtonSize.compact,
            ),
          ],
        );
      },
    );
  }
}

/// Виджет отображения характеристики в стиле character sheet
class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool isDark;

  const _StatTile({
    required this.label,
    required this.value,
    this.onTap,
    this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.smallRadius,
        child: Container(
          padding: AppSpacing.levelStepperPanel,
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
            borderRadius: AppRadii.smallRadius,
            border: Border.all(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
              width: 1,
            ),
            
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 20,
                  color: AppStyles.primaryAccent(isDark),
                ),
                AppSpacing.gap4,
              ],
              Text(
                label,
                style: AppStyles.bodySmall(isDark).copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppStyles.textSecondary(isDark),
                  height: 1.0,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              AppSpacing.gap2,
              Text(
                value,
                style: AppStyles.body(isDark).copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  color: AppStyles.text(isDark),
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
