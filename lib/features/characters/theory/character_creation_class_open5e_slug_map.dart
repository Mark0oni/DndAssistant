import '../../../core/constants/app_strings.dart';

/// Соответствует выбранному в форме русскому названию класса slug `/classes/{slug}/` в Open5e
class CharacterCreationClassOpen5eSlugMap {
  CharacterCreationClassOpen5eSlugMap._();

  /// Возвращает slug или null, если класс не распознан (например, «—»)
  static String? forRussianLabel(String? classRu) {
    final key = classRu?.trim();
    if (key == null || key.isEmpty) return null;

    switch (key) {
      case AppStrings.classBarbarian:
        return 'barbarian';
      case AppStrings.classBard:
        return 'bard';
      case AppStrings.classCleric:
        return 'cleric';
      case AppStrings.classDruid:
        return 'druid';
      case AppStrings.fighterClassDefault:
        return 'fighter';
      case AppStrings.classMonk:
        return 'monk';
      case AppStrings.classPaladin:
        return 'paladin';
      case AppStrings.classRanger:
        return 'ranger';
      case AppStrings.classRogue:
        return 'rogue';
      case AppStrings.classSorcerer:
        return 'sorcerer';
      case AppStrings.classWarlock:
        return 'warlock';
      case AppStrings.classWizard:
        return 'wizard';
      default:
        return null;
    }
  }
}
