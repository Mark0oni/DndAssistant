import '../../../core/constants/reference_constants.dart';
import 'texts/app/reference/reference_category_texts.dart';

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
      name: ReferenceCategoryTexts.favoritesName,
      description: ReferenceCategoryTexts.favoritesDescription,
      icon: 'star',
    ),
    CategoryData(
      id: ReferenceConstants.categorySpells,
      name: ReferenceCategoryTexts.spellsName,
      description: ReferenceCategoryTexts.spellsDescription,
      icon: 'auto_awesome',
    ),
    CategoryData(
      id: ReferenceConstants.categoryMonsters,
      name: ReferenceCategoryTexts.monstersName,
      description: ReferenceCategoryTexts.monstersDescription,
      icon: 'bug_report',
    ),
    CategoryData(
      id: ReferenceConstants.categoryEquipment,
      name: ReferenceCategoryTexts.equipmentName,
      description: ReferenceCategoryTexts.equipmentDescription,
      icon: 'shield',
    ),
    CategoryData(
      id: ReferenceConstants.categoryFeats,
      name: ReferenceCategoryTexts.featsName,
      description: ReferenceCategoryTexts.featsDescription,
      icon: 'stars',
    ),
    CategoryData(
      id: ReferenceConstants.categoryConditions,
      name: ReferenceCategoryTexts.conditionsName,
      description: ReferenceCategoryTexts.conditionsDescription,
      icon: 'warning',
    ),
    CategoryData(
      id: ReferenceConstants.categoryBeginnerRules,
      name: ReferenceCategoryTexts.beginnerRulesName,
      description: ReferenceCategoryTexts.beginnerRulesDescription,
      icon: 'school',
    ),
  ];
}
