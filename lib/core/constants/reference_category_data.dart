import '../../../core/constants/reference_constants.dart';

/// Модель данных категории
class CategoryData {
  final String id;
  final String name;
  final String description;
  final String icon;

  const CategoryData({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
  });
}

/// Данные категорий справочника
class ReferenceCategoryData {
  ReferenceCategoryData._();

  static const List<CategoryData> categories = [
    CategoryData(
      id: ReferenceConstants.categoryFavorites,
      name: 'Избранное',
      description: 'Сохранённые элементы справочника',
      icon: 'star',
    ),
    CategoryData(
      id: ReferenceConstants.categorySpells,
      name: 'Заклинания',
      description: 'Полный список заклинаний D&D 5e',
      icon: 'auto_awesome',
    ),
    CategoryData(
      id: ReferenceConstants.categoryMonsters,
      name: 'Монстры',
      description: 'База данных монстров и существ',
      icon: 'bug_report',
    ),
    CategoryData(
      id: ReferenceConstants.categoryEquipment,
      name: 'Снаряжение',
      description: 'Оружие, доспехи и предметы',
      icon: 'shield',
    ),
    CategoryData(
      id: ReferenceConstants.categoryFeats,
      name: 'Умения',
      description: 'Умения и фиты персонажей',
      icon: 'stars',
    ),
    CategoryData(
      id: ReferenceConstants.categoryConditions,
      name: 'Состояния',
      description: 'Различные состояния персонажей',
      icon: 'warning',
    ),
  ];
}

