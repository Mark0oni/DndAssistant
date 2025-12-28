import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/fantasy_decorations.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error}: $e'),
          backgroundColor: AppStyles.error,
        ),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.enterName),
          backgroundColor: AppStyles.error,
        ),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error}: $e'),
          backgroundColor: AppStyles.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.card(isDark),
              AppStyles.card(isDark).withOpacity(0.98),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialogHeader(
              icon: Icons.add,
              title: AppStrings.addParticipantTitle,
              subtitle: 'Добавьте NPC или монстра из Open5e',
              isDark: isDark,
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: AppStyles.paddingDialog,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppStyles.primary.withOpacity(0.3),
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
                                        const SizedBox(height: 4),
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
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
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
                      FantasyCard(
                        isDark: isDark,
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
                                const SizedBox(width: 10),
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
                            const SizedBox(height: 10),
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
                                const SizedBox(width: 10),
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
                          padding: EdgeInsets.only(top: 16),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: AppStyles.paddingDialogBottom,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _isAdding ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppStyles.text(isDark),
                        side: BorderSide(
                          color: AppStyles.primary.withOpacity(0.5),
                          width: 2,
                        ),
                        padding: AppStyles.paddingVerticalMedium,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                      ),
                      child: Text(
                        AppStrings.cancel,
                        style: AppStyles.bodyMediumBold(isDark),
                      ),
                    ),
                  ),
                  AppStyles.spacingWidthLarge,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isAdding ? null : _addParticipant,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyles.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppStyles.borderRadiusRoundValue,
                        ),
                        elevation: 4,
                        shadowColor: AppStyles.primary.withOpacity(0.4),
                      ),
                      child: const Text(
                        AppStrings.add,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppStyles.card(isDark),
                  AppStyles.card(isDark).withOpacity(0.98),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DialogHeader(
                      icon: Icons.tune,
                      title: title,
                      subtitle: 'Выберите значение',
                      isDark: isDark,
                    ),
                    Padding(
                      padding: AppStyles.paddingDialogContent,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ValueDisplay(
                            value: '$localValue',
                            color: AppStyles.primary,
                            isDark: isDark,
                          ),
                          AppStyles.spacingHeightXXLarge,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GradientIconButton(
                                icon: Icons.remove_circle_outline,
                                color: AppStyles.error,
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
                      ),
                    ),
                    Padding(
                      padding: AppStyles.paddingDialogBottom,
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppStyles.text(isDark),
                                side: BorderSide(
                                  color: AppStyles.primary.withOpacity(0.5),
                                  width: 2,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      AppStyles.borderRadiusRoundValue,
                                ),
                              ),
                              child: const Text(
                                'Готово',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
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
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 6,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (isDark ? Colors.white : Colors.black).withOpacity(0.12),
                (isDark ? Colors.white : Colors.black).withOpacity(0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.18),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : Colors.white).withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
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
                  color: AppStyles.primary,
                ),
                const SizedBox(height: 4),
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
              const SizedBox(height: 2),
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
