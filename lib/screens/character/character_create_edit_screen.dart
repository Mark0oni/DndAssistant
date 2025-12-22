import 'dart:math';
import 'package:flutter/material.dart';

import '../../models/character_model.dart';
import '../../database/db_helper.dart';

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

  Widget _ruDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      selectedItemBuilder: (context) {
        return items.map((it) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Text(
              it,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          );
        }).toList();
      },
      items: items
          .map((it) => DropdownMenuItem(
                value: it,
                child: Text(
                  it,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
      validator: validator,
      menuMaxHeight: 420,
    );
  }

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
    _abilityScoresRu.forEach(
        (rus, value) => engScores[rusToEng[rus]!] = value.clamp(1, 20));

    final conMod = _modifier(engScores['con'] ?? 10);
    final baseHp = 10 + conMod;

    final cls = (_selectedClass ?? 'Воин');
    final hitDice = hitDiceByClass[cls] ?? 'd8';

    final character = Character(
      id: widget.character?.id,
      name: _nameController.text.trim(),
      level: _level.clamp(1, 20),
      experience: widget.character?.experience ?? 0,
      race: (_selectedRace ?? 'Человек'),
      characterClass: cls,
      background: (_selectedBackground ?? '—'),
      alignment: (_selectedAlignment ?? '—'),
      abilityScores: engScores,
      maxHp: widget.character?.maxHp ?? baseHp.clamp(1, 999),
      currentHp: widget.character?.currentHp ?? baseHp.clamp(0, 999),
      armorClass: widget.character?.armorClass ?? 10,
      speed: widget.character?.speed ?? 30,
      hitDiceType: widget.character?.hitDiceType ?? hitDice,
      hitDiceUsed: widget.character?.hitDiceUsed ?? 0,
      savingThrows: widget.character?.savingThrows ?? {},
      skills: widget.character?.skills ?? {},
      expertiseSkills: widget.character?.expertiseSkills ?? {},
      conditions: widget.character?.conditions ?? const [],
      attacks: widget.character?.attacks ?? const [],
      currency: widget.character?.currency ??
          const {'cp': 0, 'sp': 0, 'ep': 0, 'gp': 0, 'pp': 0},
      knownSpells: widget.character?.knownSpells ?? const [],
      spellSlots: widget.character?.spellSlots ?? const {},
      spellcastingAbility: widget.character?.spellcastingAbility,
      equipment: widget.character?.equipment ?? const [],
      deathSaveSuccess: widget.character?.deathSaveSuccess ?? 0,
      deathSaveFail: widget.character?.deathSaveFail ?? 0,
    );

    try {
      if (widget.character == null) {
        await DBHelper.instance.insert(character);
      } else {
        await DBHelper.instance.update(character);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка сохранения: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.character == null
            ? 'Новый персонаж'
            : 'Редактировать персонажа'),
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _save)],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Имя персонажа',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Введите имя' : null,
              ),
              const SizedBox(height: 16),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Уровень (1–20)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed:
                          _level > 1 ? () => setState(() => _level--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$_level',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    IconButton(
                      onPressed:
                          _level < 20 ? () => setState(() => _level++) : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ruDropdown(
                label: 'Раса',
                icon: Icons.nature_people,
                value: _selectedRace,
                items: racesRu,
                onChanged: (v) => setState(() => _selectedRace = v),
                validator: (v) => v == null ? 'Выберите расу' : null,
              ),
              const SizedBox(height: 16),
              _ruDropdown(
                label: 'Класс',
                icon: Icons.shield,
                value: _selectedClass,
                items: classesRu,
                onChanged: (v) => setState(() => _selectedClass = v),
                validator: (v) => v == null ? 'Выберите класс' : null,
              ),
              const SizedBox(height: 16),
              _ruDropdown(
                label: 'Прошлое (Background)',
                icon: Icons.book,
                value: _selectedBackground,
                items: backgroundsRu,
                onChanged: (v) => setState(() => _selectedBackground = v),
              ),
              const SizedBox(height: 16),
              _ruDropdown(
                label: 'Мировоззрение',
                icon: Icons.balance,
                value: _selectedAlignment,
                items: alignmentsRu,
                onChanged: (v) => setState(() => _selectedAlignment = v),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Характеристики (1–20)',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          TextButton(
                              onPressed: _applyStandardArray,
                              child: const Text('Стандарт')),
                          TextButton(
                              onPressed: _roll4d6DropLowest,
                              child: const Text('4d6↓1')),
                        ],
                      ),
                      const Divider(),
                      ..._abilityScoresRu.entries.map((e) {
                        final name = e.key;
                        final value = e.value;
                        final mod = _modifier(value);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ),
                              Text('$value',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(width: 10),
                              Text(
                                mod >= 0 ? '+$mod' : '$mod',
                                style: TextStyle(
                                    fontSize: 16,
                                    color: mod >= 0
                                        ? Colors.green[700]
                                        : Colors.red[700]),
                              ),
                              const SizedBox(width: 10),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: value > 1
                                    ? () => setState(() =>
                                        _abilityScoresRu[name] =
                                            (value - 1).clamp(1, 20))
                                    : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: value < 20
                                    ? () => setState(() =>
                                        _abilityScoresRu[name] =
                                            (value + 1).clamp(1, 20))
                                    : null,
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(
                      widget.character == null
                          ? 'Создать персонажа'
                          : 'Сохранить',
                      style: const TextStyle(fontSize: 18)),
                ),
              ),
            ],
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
