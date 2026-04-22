import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surface.dart';
import 'dice_chip.dart';
import 'dice_stepper_tile.dart';
import 'dice_result_panel.dart';
import 'dice_history_row.dart';

/// Модель для записи в истории бросков
class RollEntry {
  final int sides;
  final int count;
  final int modifier;
  final List<int> rolls;
  final int total;
  final DateTime at;

  const RollEntry({
    required this.sides,
    required this.count,
    required this.modifier,
    required this.rolls,
    required this.total,
    required this.at,
  });
}

/// Карточка с Dice Roller
class DiceRollerCard extends StatefulWidget {
  final bool isDark;

  const DiceRollerCard({super.key, required this.isDark});

  @override
  State<DiceRollerCard> createState() => _DiceRollerCardState();
}

class _DiceRollerCardState extends State<DiceRollerCard> {
  final _rng = math.Random();

  int _diceSides = 20;
  int _diceCount = 1;
  int _modifier = 0;

  int? _lastTotal;
  List<int> _lastRolls = const [];
  final List<RollEntry> _history = [];
  bool _isRolling = false;

  void _setDice(int sides) {
    setState(() => _diceSides = sides);
  }

  void _roll() async {
    if (_isRolling || !mounted) return;
    
    try {
      setState(() => _isRolling = true);

      const duration = Duration(milliseconds: 600);
      final end = DateTime.now().add(duration);

      while (DateTime.now().isBefore(end)) {
        if (!mounted) return;
        try {
          setState(() {
            _lastRolls = List<int>.generate(
              _diceCount,
              (_) => _rng.nextInt(_diceSides) + 1,
            );
            _lastTotal = _lastRolls.fold<int>(0, (sum, v) => sum + v) + _modifier;
          });
        } catch (e) {
          if (!mounted) return;
          break;
        }
        await Future.delayed(const Duration(milliseconds: 50));
      }

      if (!mounted) return;

      final rolls = List<int>.generate(
        _diceCount,
        (_) => _rng.nextInt(_diceSides) + 1,
      );
      final total = rolls.fold<int>(0, (sum, v) => sum + v) + _modifier;

      if (!mounted) return;
      
      setState(() {
        _isRolling = false;
        _lastRolls = rolls;
        _lastTotal = total;
        _history.insert(
          0,
          RollEntry(
            sides: _diceSides,
            count: _diceCount,
            modifier: _modifier,
            rolls: rolls,
            total: total,
            at: DateTime.now(),
          ),
        );
        if (_history.length > 5) _history.removeLast();
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRolling = false;
        });
      }
    }
  }

  void _reset() {
    setState(() {
      _diceSides = 20;
      _diceCount = 1;
      _modifier = 0;
      _lastTotal = null;
      _lastRolls = [];
      _history.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final secondary = AppStyles.textSecondary(widget.isDark);
    final textTheme = Theme.of(context).textTheme;

    return AppSurface(
      isDark: widget.isDark,
      variant: AppSurfaceVariant.card,
      padding: AppStyles.paddingLarge,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DiceResultPanel(
              isDark: widget.isDark,
              diceLabel: '${_diceCount}d$_diceSides'
                  '${_modifier == 0 ? '' : _modifier > 0 ? '+$_modifier' : '$_modifier'}',
              total: _lastTotal,
              rolls: _lastRolls,
              modifier: _modifier,
            ),
            AppSpacing.gap14,
            LayoutBuilder(builder: (context, constraints) {
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  for (final s in const [4, 6, 8, 10, 12, 20, 100])
                    DiceChip(
                      sides: s,
                      selected: _diceSides == s,
                      onTap: () => _setDice(s),
                    ),
                ],
              );
            }),
            AppSpacing.gap16,
            Row(
              children: [
                Expanded(
                  child: DiceStepperTile(
                    title: 'Кубов',
                    value: _diceCount,
                    min: 1,
                    max: 20,
                    onChanged: (v) => setState(() => _diceCount = v),
                  ),
                ),
                AppSpacing.w12,
                Expanded(
                  child: DiceStepperTile(
                    title: 'Модиф.',
                    value: _modifier,
                    min: -20,
                    max: 20,
                    showSign: true,
                    onChanged: (v) => setState(() => _modifier = v),
                  ),
                ),
              ],
            ),
            AppSpacing.gap16,
            AppButton(
              label: _isRolling ? 'Бросаем...' : 'Бросить',
              icon: Icons.auto_awesome,
              onPressed: _roll,
              isLoading: _isRolling,
              isFullWidth: true,
            ),
            AppSpacing.gap12,
            Row(
              children: [
                Container(
                  padding: AppSpacing.tiny,
                  decoration: BoxDecoration(
                    color: AppStyles.primaryAccent(widget.isDark).withOpacity(widget.isDark ? 0.18 : 0.12),
                    borderRadius: AppRadii.smallRadius,
                    border: Border.all(
                      color: AppStyles.primaryAccent(widget.isDark).withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.history,
                    color: AppStyles.primaryAccent(widget.isDark),
                    size: 18,
                  ),
                ),
                AppSpacing.w12,
                Expanded(
                  child: Text(
                    'История',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppStyles.primaryAccent(widget.isDark),
                    ),
                  ),
                ),
                AppSpacing.w8,
                Text(
                  'последние 5',
                  style: textTheme.bodySmall?.copyWith(
                    color: secondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                AppSpacing.w8,
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _history.isEmpty ? null : _reset,
                    borderRadius: AppRadii.pillRadius,
                    child: Container(
                      padding: AppSpacing.tiny,
                      decoration: BoxDecoration(
                        color: _history.isEmpty
                            ? Colors.transparent
                            : AppStyles.gameHighlightRed(widget.isDark)
                                .withOpacity(widget.isDark ? 0.18 : 0.12),
                        borderRadius: AppRadii.pillRadius,
                        border: Border.all(
                          color: _history.isEmpty
                              ? AppStyles.steel.withOpacity(0.3)
                              : AppStyles.gameHighlightRed(widget.isDark)
                                  .withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.refresh,
                        color: _history.isEmpty
                            ? AppStyles.textSecondary(widget.isDark)
                            : AppStyles.gameHighlightRed(widget.isDark),
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.gap10,
            if (_history.isEmpty)
              Container(
                padding: AppStyles.paddingMedium,
                decoration: BoxDecoration(
                  color: (widget.isDark ? Colors.white : Colors.black)
                      .withOpacity(0.06),
                  borderRadius: AppRadii.mediumRadius,
                  border: Border.all(
                    color: (widget.isDark ? Colors.white : Colors.black)
                        .withOpacity(0.15),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Сделай первый бросок — здесь появятся результаты.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: secondary,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              Column(
                children: [
                  for (final e in _history.take(6))
                    DiceHistoryRow(entry: e, isDark: widget.isDark),
                  if (_history.length > 6)
                    Padding(
                      padding: AppSpacing.padTop6,
                      child: Text(
                        'Ещё ${_history.length - 6}… (прокрути экран, чтобы увидеть всё)',
                        style: textTheme.bodySmall?.copyWith(color: secondary),
                      ),
                    )
                ],
              ),
          ],
      ),
    );
  }
}
