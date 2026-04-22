import 'package:flutter/material.dart';

import '../../../../core/constants/reference_filter_data.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailMonster {
  ReferenceDetailMonster._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final basicInfo = <String, String>{};
    if (ReferenceDetailShared.hasData(item.data, 'size')) {
      basicInfo['Размер'] = item.data['size'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'type')) {
      final type = item.data['type'].toString();
      basicInfo['Тип'] =
          ReferenceFilterData.getMonsterTypeRu(type) ?? type;
    }
    if (ReferenceDetailShared.hasData(item.data, 'alignment')) {
      basicInfo['Мировоззрение'] = item.data['alignment'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'armorClass')) {
      basicInfo['Класс доспеха'] = item.data['armorClass'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'hitPoints')) {
      basicInfo['Очки здоровья'] = item.data['hitPoints'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'hitDice')) {
      basicInfo['Кости хитов'] = item.data['hitDice'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'speed')) {
      basicInfo['Скорость'] =
          ReferenceDetailShared.formatSpeed(item.data['speed']);
    }
    if (ReferenceDetailShared.hasData(item.data, 'challengeRating')) {
      basicInfo['Рейтинг опасности'] =
          item.data['challengeRating'].toString();
    }

    final abilities = ReferenceDetailShared.buildAbilitiesList(item.data);
    return [
      SectionToolbar(
        title: 'Основная информация',
        subtitle: 'Характеристики существа',
        icon: Icons.info_outline,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildInfoGrid(context, basicInfo, isDark),
      if (abilities.isNotEmpty) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: 'Характеристики',
          subtitle: 'Силовые показатели',
          icon: Icons.fitness_center,
          isDark: isDark,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildAbilitiesCard(context, abilities, isDark),
      ],
    ];
  }
}
