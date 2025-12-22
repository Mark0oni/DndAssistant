import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../database/db_helper.dart';
import '../../models/character_model.dart';
import '../../providers/theme_provider.dart';
import '../../styles/app_styles.dart';

class CharacterSheetScreen extends StatefulWidget {
  final Character character;
  const CharacterSheetScreen({super.key, required this.character});

  @override
  State<CharacterSheetScreen> createState() => _CharacterSheetScreenState();
}

class _CharacterSheetScreenState extends State<CharacterSheetScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  late Character _c;

  bool _dirty = false;

  static const abilityRu = {
    'str': 'Сила',
    'dex': 'Ловкость',
    'con': 'Телосложение',
    'int': 'Интеллект',
    'wis': 'Мудрость',
    'cha': 'Харизма',
  };

  static const skills = [
    'Акробатика',
    'Анализ',
    'Атлетика',
    'Внимательность',
    'Выживание',
    'Выступление',
    'Запугивание',
    'История',
    'Ловкость рук',
    'Магия',
    'Медицина',
    'Обман',
    'Природа',
    'Проницательность',
    'Религия',
    'Скрытность',
    'Убеждение',
    'Уход за животными',
  ];

  static const skillAbility = {
    'Акробатика': 'dex',
    'Ловкость рук': 'dex',
    'Скрытность': 'dex',
    'Атлетика': 'str',
    'Анализ': 'int',
    'История': 'int',
    'Магия': 'int',
    'Природа': 'int',
    'Религия': 'int',
    'Внимательность': 'wis',
    'Выживание': 'wis',
    'Медицина': 'wis',
    'Проницательность': 'wis',
    'Уход за животными': 'wis',
    'Выступление': 'cha',
    'Запугивание': 'cha',
    'Обман': 'cha',
    'Убеждение': 'cha',
  };

  static const conditionsAll = [
    'Ослеплён',
    'Оглушён',
    'Очарован',
    'Испуган',
    'Захвачен',
    'Опутан',
    'Парализован',
    'Отравлен',
    'Окаменевший',
    'Сбит с ног',
    'Без сознания',
    'Невидим',
    'Обездвижен',
  ];

  @override
  void initState() {
    super.initState();
    _c = widget.character;
    _tab = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  // DnD math
  int _mod(int score) => ((score - 10) / 2).floor();
  int _score(String ability) => (_c.abilityScores[ability] ?? 10).clamp(1, 20);
  int _pb() => _c.proficiencyBonus;
  String _fmt(int v) => v >= 0 ? '+$v' : '$v';

  int _savingThrowBonus(String ability) {
    final base = _mod(_score(ability));
    final prof = (_c.savingThrows[ability] == true) ? _pb() : 0;
    return base + prof;
  }

  int _skillBonus(String skill) {
    final ab = skillAbility[skill] ?? 'wis';
    final base = _mod(_score(ab));
    final prof = (_c.skills[skill] == true) ? _pb() : 0;
    final exp = (_c.expertiseSkills[skill] == true) ? _pb() : 0;
    return base + prof + exp;
  }

  int _passivePerception() => 10 + _skillBonus('Внимательность');

  int _spellMod() {
    final a = _c.spellcastingAbility;
    if (a == null) return 0;
    return _mod(_score(a));
  }

  int _spellSaveDc() => 8 + _pb() + _spellMod();
  int _spellAttackBonus() => _pb() + _spellMod();

  Future<void> _persist(Character updated) async {
    setState(() {
      _c = updated;
      _dirty = true;
    });
    await DBHelper.instance.update(updated);
  }

  // UI helpers
  Future<T?> _showStyledDialog<T>({
    required String title,
    required Widget body,
    required List<Widget> actions,
    double maxHeightFactor = 0.72,
  }) {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;

    return showDialog<T>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final size = MediaQuery.of(ctx).size;
        final maxH = size.height * maxHeightFactor;
        final maxW = size.width * 0.92;

        return Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH, maxWidth: maxW),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppStyles.card(isDark),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [AppStyles.cardShadow],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(title, style: AppStyles.titleMedium(isDark)),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: body,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 12,
                          runSpacing: 8,
                          children: actions,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _card({required Widget child}) => Card(
        elevation: 2,
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      );

  Widget _statTile({
    required String label,
    required String value,
    VoidCallback? onTap,
    IconData? icon,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: Colors.white.withOpacity(0.85)),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).hintColor,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  // Build
  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _dirty);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _c.name,
            style: const TextStyle(
                fontWeight: FontWeight.w900, color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _dirty),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: AppStyles.primary,
          foregroundColor: Colors.white,
          bottom: TabBar(
            controller: _tab,
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withOpacity(0.75),
            indicatorColor: Colors.white,
            tabs: const [
              Tab(text: 'Обзор'),
              Tab(text: 'Навыки'),
              Tab(text: 'Бой'),
              Tab(text: 'Атаки'),
              Tab(text: 'Магия'),
              Tab(text: 'Инвентарь'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            controller: _tab,
            children: [
              _overview(isDark),
              _skillsTab(),
              _combatTab(),
              _attacksTab(),
              _spellsTab(),
              _inventoryTab(),
            ],
          ),
        ),
      ),
    );
  }

  // Overview
  Widget _overview(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_c.race} • ${_c.characterClass}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Уровень ${_c.level} • Бонус мастерства ${_fmt(_pb())}',
                  style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 6),
              Text('Прошлое: ${_c.background} • Мировоззрение: ${_c.alignment}',
                  style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 10),
              Text('Пассивная внимательность: ${_passivePerception()}',
                  style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _statTile(
                      label: 'КД',
                      value: '${_c.armorClass}',
                      onTap: _editArmorClass,
                      icon: Icons.shield_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statTile(
                      label: 'Скорость',
                      value: '${_c.speed} фт',
                      onTap: _editSpeed,
                      icon: Icons.directions_run,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _statTile(
                      label: 'ХП',
                      value: '${_c.currentHp}/${_c.maxHp}',
                      onTap: _editHp,
                      icon: Icons.favorite_border,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statTile(
                      label: 'Кости хитов',
                      value: '${_c.hitDiceUsed}/${_c.level} ${_c.hitDiceType}',
                      onTap: _editHitDice,
                      icon: Icons.casino_outlined,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Характеристики',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              LayoutBuilder(builder: (ctx, cst) {
                final w = cst.maxWidth;
                final cross = w < 360 ? 2 : 3;
                return GridView.count(
                  crossAxisCount: cross,
                  childAspectRatio: 1.05,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: ['str', 'dex', 'con', 'int', 'wis', 'cha'].map((a) {
                    final s = _score(a);
                    final m = _mod(s);
                    return InkWell(
                      onTap: () => _editAbility(a),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              abilityRu[a]!,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$s',
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _fmt(m),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: m >= 0
                                    ? Colors.green[700]
                                    : Colors.red[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Спасброски',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: ['str', 'dex', 'con', 'int', 'wis', 'cha'].map((a) {
                  final v = _savingThrowBonus(a);
                  final prof = (_c.savingThrows[a] == true);
                  return FilterChip(
                    label:
                        Text('${abilityRu[a]} ${_fmt(v)}${prof ? ' ✓' : ''}'),
                    selected: prof,
                    onSelected: (_) => _toggleSaveProf(a),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Состояния',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: conditionsAll.map((cnd) {
                  final selected = _c.conditions.contains(cnd);
                  return FilterChip(
                    label: Text(cnd),
                    selected: selected,
                    onSelected: (_) => _toggleCondition(cnd),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Skills
  Widget _skillsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Навыки',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text('Нажми на навык — настрой владение/экспертизу.',
                  style: TextStyle(
                      color: Theme.of(context).hintColor, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ...skills.map((sk) {
          final ab = skillAbility[sk] ?? 'wis';
          final bonus = _skillBonus(sk);
          final prof = _c.skills[sk] == true;
          final exp = _c.expertiseSkills[sk] == true;
          return Card(
            child: ListTile(
              title: Text(sk),
              subtitle: Text('Характеристика: ${abilityRu[ab]}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_fmt(bonus),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 10),
                  if (exp) const Icon(Icons.star, color: Colors.amber),
                  if (prof && !exp)
                    const Icon(Icons.check_circle, color: Colors.green),
                ],
              ),
              onTap: () => _editSkill(sk),
            ),
          );
        }),
      ],
    );
  }

  // Combat
  Widget _combatTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _card(
          child: Row(
            children: [
              Expanded(
                child: _statTile(
                  label: 'КД',
                  value: '${_c.armorClass}',
                  onTap: _editArmorClass,
                  icon: Icons.shield_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statTile(
                  label: 'Скорость',
                  value: '${_c.speed} фт',
                  onTap: _editSpeed,
                  icon: Icons.directions_run,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          child: Row(
            children: [
              Expanded(
                child: _statTile(
                  label: 'ХП',
                  value: '${_c.currentHp}/${_c.maxHp}',
                  onTap: _editHp,
                  icon: Icons.favorite_border,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statTile(
                  label: 'Кости хитов',
                  value: '${_c.hitDiceUsed}/${_c.level} ${_c.hitDiceType}',
                  onTap: _editHitDice,
                  icon: Icons.casino_outlined,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Спасброски от смерти',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              _deathSavesRow(
                label: 'Успехи',
                value: _c.deathSaveSuccess,
                onChange: (v) => _persist(_c.copyWith(deathSaveSuccess: v)),
              ),
              const SizedBox(height: 8),
              _deathSavesRow(
                label: 'Провалы',
                value: _c.deathSaveFail,
                onChange: (v) => _persist(_c.copyWith(deathSaveFail: v)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _persist(
                    _c.copyWith(deathSaveSuccess: 0, deathSaveFail: 0)),
                icon: const Icon(Icons.refresh),
                label: const Text('Сбросить'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _deathSavesRow({
    required String label,
    required int value,
    required ValueChanged<int> onChange,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 86,
          child:
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 8),
        ...List.generate(3, (i) {
          final checked = value >= i + 1;
          return Checkbox(
            value: checked,
            onChanged: (_) {
              final next = checked ? i : (i + 1);
              onChange(next.clamp(0, 3));
            },
          );
        }),
      ],
    );
  }

  // Attacks
  Widget _attacksTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _card(
          child: Row(
            children: [
              const Expanded(
                child: Text('Атаки и оружие',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              ),
              ElevatedButton.icon(
                onPressed: _addAttack,
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_c.attacks.isEmpty)
          _card(child: const Text('Пока нет атак. Добавь оружие/атаку.')),
        ..._c.attacks.asMap().entries.map((entry) {
          final idx = entry.key;
          final a = entry.value;

          final name = (a['name'] ?? 'Атака').toString();
          final ability = (a['ability'] ?? 'str').toString();
          final proficient = a['proficient'] == true;

          final override = a['bonusOverride'];
          int bonus;
          if (override is num) {
            bonus = override.toInt();
          } else {
            bonus = _mod(_score(ability)) + (proficient ? _pb() : 0);
          }

          final damage = (a['damage'] ?? '').toString();
          final dmgType = (a['damageType'] ?? '').toString();

          return Card(
            child: ListTile(
              title: Text(name),
              subtitle: Text(
                'Бонус атаки: ${_fmt(bonus)} • Урон: ${damage.isEmpty ? '—' : damage}${dmgType.isEmpty ? '' : ' ($dmgType)'}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () => _attackMenu(idx),
              ),
            ),
          );
        }),
      ],
    );
  }

  // Spells
  Widget _spellsTab() {
    final ability = _c.spellcastingAbility;
    final mod = _spellMod();
    final dc = (ability == null) ? '—' : '${_spellSaveDc()}';
    final atk = (ability == null) ? '—' : _fmt(_spellAttackBonus());

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Магия',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                value: ability,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Ключевая характеристика',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: null, child: Text('—')),
                  DropdownMenuItem(value: 'int', child: Text('Интеллект')),
                  DropdownMenuItem(value: 'wis', child: Text('Мудрость')),
                  DropdownMenuItem(value: 'cha', child: Text('Харизма')),
                ],
                onChanged: (v) => _persist(_c.copyWith(spellcastingAbility: v)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _statTile(
                          label: 'Мод. магии',
                          value: ability == null ? '—' : _fmt(mod))),
                  const SizedBox(width: 10),
                  Expanded(child: _statTile(label: 'DC', value: dc)),
                  const SizedBox(width: 10),
                  Expanded(child: _statTile(label: 'Атк', value: atk)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Row(
            children: [
              const Expanded(
                child: Text('Слоты заклинаний',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              ),
              OutlinedButton.icon(
                onPressed: _editSpellSlots,
                icon: const Icon(Icons.tune),
                label: const Text('Настроить'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(child: _slotsGrid()),
      ],
    );
  }

  Widget _slotsGrid() {
    final tiles = <Widget>[];
    for (int lvl = 1; lvl <= 9; lvl++) {
      final key = '$lvl';
      final slot = _c.spellSlots[key] ?? {'max': 0, 'used': 0};
      final max = (slot['max'] ?? 0).clamp(0, 99);
      final used = (slot['used'] ?? 0).clamp(0, max);

      tiles.add(
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Ур. $lvl',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('$used / $max',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(builder: (ctx, cst) {
      final cross = cst.maxWidth < 360 ? 2 : 3;
      return GridView.count(
        crossAxisCount: cross,
        childAspectRatio: 1.3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: tiles,
      );
    });
  }

  // Inventory
  Widget _inventoryTab() {
    final cur = _c.currency;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _card(
          child: Row(
            children: [
              const Expanded(
                child: Text('Деньги',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              ),
              OutlinedButton.icon(
                onPressed: _editCurrency,
                icon: const Icon(Icons.edit),
                label: const Text('Изменить'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.spaceAround,
            children: [
              _moneyTile('ММ', cur['cp'] ?? 0),
              _moneyTile('СМ', cur['sp'] ?? 0),
              _moneyTile('ЭМ', cur['ep'] ?? 0),
              _moneyTile('ЗМ', cur['gp'] ?? 0),
              _moneyTile('ПМ', cur['pp'] ?? 0),
            ],
          ),
        ),
      ],
    );
  }

  Widget _moneyTile(String label, int value) => SizedBox(
        width: 72,
        child: Column(
          children: [
            Text('$value',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: Theme.of(context).hintColor)),
          ],
        ),
      );

  // Dialogs and actions

  Future<void> _editAbility(String ability) async {
    final current = _score(ability);
    final res = await _numberPickerDialog(
      title: 'Изменить: ${abilityRu[ability]}',
      subtitle: 'Допустимо 1–20',
      initial: current,
      min: 1,
      max: 20,
    );
    if (res == null) return;

    final newScores = Map<String, int>.from(_c.abilityScores);
    newScores[ability] = res.clamp(1, 20);
    await _persist(_c.copyWith(abilityScores: newScores));
  }

  Future<void> _toggleSaveProf(String ability) async {
    final map = Map<String, bool>.from(_c.savingThrows);
    map[ability] = !(map[ability] == true);
    await _persist(_c.copyWith(savingThrows: map));
  }

  Future<void> _editSkill(String skill) async {
    bool p = _c.skills[skill] == true;
    bool e = _c.expertiseSkills[skill] == true;

    await _showStyledDialog<void>(
      title: skill,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Бонус: ${_fmt(_skillBonus(skill))}',
                  style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Владение'),
                value: p,
                onChanged: (v) => setLocal(() {
                  p = v;
                  if (!p) e = false;
                }),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Экспертиза (2× бонус мастерства)'),
                value: e,
                onChanged: p ? (v) => setLocal(() => e = v) : null,
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена')),
        ElevatedButton(
          style: AppStyles.buttonPrimary,
          onPressed: () async {
            final skillsMap = Map<String, bool>.from(_c.skills);
            final expMap = Map<String, bool>.from(_c.expertiseSkills);
            skillsMap[skill] = p;
            expMap[skill] = e;
            await _persist(
                _c.copyWith(skills: skillsMap, expertiseSkills: expMap));
            if (mounted) Navigator.pop(context);
          },
          child: const Text('Сохранить'),
        ),
      ],
    );
  }

  Future<void> _editHp() async {
    final max = await _numberPickerDialog(
      title: 'Максимум ХП',
      subtitle: '1–999',
      initial: _c.maxHp,
      min: 1,
      max: 999,
    );
    if (max == null) return;

    final cur = await _numberPickerDialog(
      title: 'Текущие ХП',
      subtitle: '0–$max',
      initial: _c.currentHp.clamp(0, max),
      min: 0,
      max: max,
    );
    if (cur == null) return;

    await _persist(_c.copyWith(maxHp: max, currentHp: cur));
  }

  Future<void> _editArmorClass() async {
    final ac = await _numberPickerDialog(
      title: 'Класс доспеха (КД)',
      subtitle: '1–50',
      initial: _c.armorClass,
      min: 1,
      max: 50,
    );
    if (ac == null) return;
    await _persist(_c.copyWith(armorClass: ac));
  }

  Future<void> _editSpeed() async {
    final sp = await _numberPickerDialog(
      title: 'Скорость',
      subtitle: '0–200',
      initial: _c.speed,
      min: 0,
      max: 200,
    );
    if (sp == null) return;
    await _persist(_c.copyWith(speed: sp));
  }

  Future<void> _editHitDice() async {
    final used = await _numberPickerDialog(
      title: 'Использовано костей хитов',
      subtitle: '0–${_c.level}',
      initial: _c.hitDiceUsed.clamp(0, _c.level),
      min: 0,
      max: _c.level,
    );
    if (used == null) return;
    await _persist(_c.copyWith(hitDiceUsed: used));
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

  Future<int?> _numberPickerDialog({
    required String title,
    required String subtitle,
    required int initial,
    required int min,
    required int max,
  }) async {
    int v = initial.clamp(min, max);

    return _showStyledDialog<int>(
      title: title,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(subtitle,
                  style: TextStyle(color: Theme.of(context).hintColor)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: v > min ? () => setLocal(() => v--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  const SizedBox(width: 8),
                  Text('$v',
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: v < max ? () => setLocal(() => v++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена')),
        ElevatedButton(
          style: AppStyles.buttonPrimary,
          onPressed: () => Navigator.pop(context, v),
          child: const Text('Ок'),
        ),
      ],
      maxHeightFactor: 0.46,
    );
  }

  // Spell Slots
  Future<void> _editSpellSlots() async {
    final tmp = Map<String, Map<String, int>>.from(
      _c.spellSlots.map((k, v) => MapEntry(k, Map<String, int>.from(v))),
    );

    await _showStyledDialog<void>(
      title: 'Слоты заклинаний',
      maxHeightFactor: 0.78,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          Widget controlsRow({
            required String label,
            required int value,
            required VoidCallback? onMinus,
            required VoidCallback? onPlus,
          }) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$label:',
                    style: TextStyle(color: Theme.of(context).hintColor)),
                const SizedBox(width: 6),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 34, minHeight: 34),
                  onPressed: onMinus,
                  icon: const Icon(Icons.remove_circle_outline, size: 22),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 34, minHeight: 34),
                  onPressed: onPlus,
                  icon: const Icon(Icons.add_circle_outline, size: 22),
                ),
              ],
            );
          }

          Widget rowFor(int lvl) {
            final key = '$lvl';
            final slot = tmp[key] ?? {'max': 0, 'used': 0};
            final max = (slot['max'] ?? 0).clamp(0, 99);
            final used = (slot['used'] ?? 0).clamp(0, max);

            void setMax(int v) {
              final newMax = v.clamp(0, 99);
              final newUsed = used.clamp(0, newMax);
              tmp[key] = {'max': newMax, 'used': newUsed};
            }

            void setUsed(int v) {
              final newUsed = v.clamp(0, max);
              tmp[key] = {'max': max, 'used': newUsed};
            }

            return LayoutBuilder(
              builder: (ctx, cst) {
                final narrow = cst.maxWidth < 380;

                final top = Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text('Ур. $lvl',
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: narrow
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                controlsRow(
                                  label: 'Макс',
                                  value: max,
                                  onMinus: max > 0
                                      ? () => setLocal(() => setMax(max - 1))
                                      : null,
                                  onPlus: () => setLocal(() => setMax(max + 1)),
                                ),
                                const SizedBox(height: 6),
                                controlsRow(
                                  label: 'Трат',
                                  value: used,
                                  onMinus: used > 0
                                      ? () => setLocal(() => setUsed(used - 1))
                                      : null,
                                  onPlus: used < max
                                      ? () => setLocal(() => setUsed(used + 1))
                                      : null,
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: controlsRow(
                                    label: 'Макс',
                                    value: max,
                                    onMinus: max > 0
                                        ? () => setLocal(() => setMax(max - 1))
                                        : null,
                                    onPlus: () =>
                                        setLocal(() => setMax(max + 1)),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: controlsRow(
                                    label: 'Трат',
                                    value: used,
                                    onMinus: used > 0
                                        ? () =>
                                            setLocal(() => setUsed(used - 1))
                                        : null,
                                    onPlus: used < max
                                        ? () =>
                                            setLocal(() => setUsed(used + 1))
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                );

                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(
                        bottom:
                            BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                  child: top,
                );
              },
            );
          }

          return Column(
            children: [for (int lvl = 1; lvl <= 9; lvl++) rowFor(lvl)],
          );
        },
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть')),
        ElevatedButton(
          style: AppStyles.buttonPrimary,
          onPressed: () async {
            tmp.removeWhere(
                (k, v) => (v['max'] ?? 0) == 0 && (v['used'] ?? 0) == 0);
            Navigator.pop(context);
            await _persist(_c.copyWith(spellSlots: tmp));
          },
          child: const Text('Сохранить'),
        ),
      ],
    );
  }

  // Attacks and Weapons
  Future<void> _addAttack() async {
    final attack = await _attackDialog();
    if (attack == null) return;
    final list = List<Map<String, dynamic>>.from(_c.attacks)..add(attack);
    await _persist(_c.copyWith(attacks: list));
  }

  Future<void> _attackMenu(int idx) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Редактировать'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Удалить'),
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
      final updated = await _attackDialog(initial: _c.attacks[idx]);
      if (updated == null) return;
      final list = List<Map<String, dynamic>>.from(_c.attacks);
      list[idx] = updated;
      await _persist(_c.copyWith(attacks: list));
    }
  }

  Future<Map<String, dynamic>?> _attackDialog(
      {Map<String, dynamic>? initial}) async {
    final nameCtl =
        TextEditingController(text: (initial?['name'] ?? '').toString());
    final dmgCtl =
        TextEditingController(text: (initial?['damage'] ?? '').toString());
    final typeCtl =
        TextEditingController(text: (initial?['damageType'] ?? '').toString());
    final notesCtl =
        TextEditingController(text: (initial?['notes'] ?? '').toString());

    String ability = (initial?['ability'] ?? 'str').toString();
    bool proficient = initial?['proficient'] == true;

    final bonusOverrideCtl = TextEditingController(
      text: initial?['bonusOverride'] == null
          ? ''
          : '${initial?['bonusOverride']}',
    );

    final res = await _showStyledDialog<Map<String, dynamic>>(
      title: initial == null ? 'Новая атака' : 'Редактировать атаку',
      maxHeightFactor: 0.74,
      body: StatefulBuilder(
        builder: (ctx, setLocal) {
          return Column(
            children: [
              TextField(
                controller: nameCtl,
                decoration: const InputDecoration(
                    labelText: 'Название', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: ability,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Характеристика (STR/DEX)',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'str', child: Text('Сила')),
                  DropdownMenuItem(value: 'dex', child: Text('Ловкость')),
                ],
                onChanged: (v) => setLocal(() => ability = v ?? 'str'),
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Владение оружием'),
                value: proficient,
                onChanged: (v) => setLocal(() => proficient = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bonusOverrideCtl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Бонус атаки (опц.)',
                  hintText: 'Если пусто — считается автоматически',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dmgCtl,
                decoration: const InputDecoration(
                  labelText: 'Урон',
                  hintText: 'например: 1d8+3',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: typeCtl,
                decoration: const InputDecoration(
                  labelText: 'Тип урона',
                  hintText: 'колющий/рубящий/дробящий',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Заметки',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена')),
        ElevatedButton(
          style: AppStyles.buttonPrimary,
          onPressed: () {
            final name =
                nameCtl.text.trim().isEmpty ? 'Атака' : nameCtl.text.trim();
            int? override;
            final raw = bonusOverrideCtl.text.trim();
            if (raw.isNotEmpty) override = int.tryParse(raw);

            Navigator.pop(context, {
              'name': name,
              'ability': ability,
              'proficient': proficient,
              'bonusOverride': override,
              'damage': dmgCtl.text.trim(),
              'damageType': typeCtl.text.trim(),
              'notes': notesCtl.text.trim(),
            });
          },
          child: const Text('Сохранить'),
        ),
      ],
    );

    return res;
  }

  // Currency editor
  Future<void> _editCurrency() async {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDark;

    final cp = TextEditingController(text: '${_c.currency['cp'] ?? 0}');
    final sp = TextEditingController(text: '${_c.currency['sp'] ?? 0}');
    final ep = TextEditingController(text: '${_c.currency['ep'] ?? 0}');
    final gp = TextEditingController(text: '${_c.currency['gp'] ?? 0}');
    final pp = TextEditingController(text: '${_c.currency['pp'] ?? 0}');

    int toInt(TextEditingController c) =>
        int.tryParse(c.text.trim())?.clamp(0, 999999) ?? 0;

    final result = await _showStyledDialog<Map<String, int>>(
      title: 'Деньги',
      maxHeightFactor: 0.74,
      body: Column(
        children: [
          _moneyField(isDark, 'Медные (ММ)', cp),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Серебряные (СМ)', sp),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Электрум (ЭМ)', ep),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Золотые (ЗМ)', gp),
          const SizedBox(height: 10),
          _moneyField(isDark, 'Платиновые (ПМ)', pp),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена')),
        ElevatedButton(
          style: AppStyles.buttonPrimary,
          onPressed: () {
            Navigator.pop(context, {
              'cp': toInt(cp),
              'sp': toInt(sp),
              'ep': toInt(ep),
              'gp': toInt(gp),
              'pp': toInt(pp),
            });
          },
          child: const Text('Сохранить'),
        ),
      ],
    );

    if (result == null) return;
    await _persist(_c.copyWith(currency: result));
  }

  Widget _moneyField(
      bool isDark, String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: AppStyles.inputDecoration(isDark).copyWith(labelText: label),
    );
  }
}
