/// Раздел листа персонажа для подсказки «?» (кроме блока характеристик — см. лист теории создания)
enum CharacterSheetTheoryKind {
  skills,
  attacks,
  magic,
  inventory,

  /// КД, скорость, ОЗ, кости хитов
  battleStats,

  /// Спасброски по характеристикам и галочка владения
  savingThrows,

  /// Список состояний
  conditions,

  /// Бонус мастерства на карточке и пассивная внимательность
  proficiencyAndPassive,
}
