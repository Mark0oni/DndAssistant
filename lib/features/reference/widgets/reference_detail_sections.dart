import 'package:flutter/material.dart';

import '../../../core/constants/reference_constants.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import 'detail/reference_detail_beginner_rule.dart';
import 'detail/reference_detail_condition.dart';
import 'detail/reference_detail_equipment.dart';
import 'detail/reference_detail_feat.dart';
import 'detail/reference_detail_monster.dart';
import 'detail/reference_detail_spell.dart';

/// Виджеты для отображения секций детальной информации элементов справочника
class ReferenceDetailSections {
  ReferenceDetailSections._();

  /// Построить секции данных в зависимости от категории
  static List<Widget> buildDataSections(
    BuildContext context,
    ReferenceItem item,
    bool isDark,
    String categoryId,
  ) {
    switch (categoryId) {
      case ReferenceConstants.categorySpells:
        return ReferenceDetailSpell.build(context, item, isDark);
      case ReferenceConstants.categoryMonsters:
        return ReferenceDetailMonster.build(context, item, isDark);
      case ReferenceConstants.categoryEquipment:
        return ReferenceDetailEquipment.build(context, item, isDark);
      case ReferenceConstants.categoryFeats:
        return ReferenceDetailFeat.build(context, item, isDark);
      case ReferenceConstants.categoryConditions:
        return ReferenceDetailCondition.build(context, item, isDark);
      case ReferenceConstants.categoryBeginnerRules:
        return ReferenceDetailBeginnerRule.build(context, item, isDark);
      default:
        return [];
    }
  }
}
