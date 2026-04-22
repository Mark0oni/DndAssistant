import 'package:flutter/material.dart';

import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailEquipment {
  ReferenceDetailEquipment._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final info = <String, String>{};
    if (ReferenceDetailShared.hasData(item.data, 'type')) {
      info['Тип'] = item.data['type'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'cost')) {
      info['Стоимость'] = item.data['cost'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'weight')) {
      info['Вес'] = item.data['weight'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'damage')) {
      info['Урон'] = item.data['damage'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'armorClass')) {
      info['Класс доспеха'] = item.data['armorClass'].toString();
    }

    return [
      SectionToolbar(
        title: 'Характеристики',
        subtitle: 'Параметры предмета',
        icon: Icons.shield,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildInfoGrid(context, info, isDark),
      if (ReferenceDetailShared.hasData(item.data, 'properties') &&
          item.data['properties'] is List) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: 'Свойства',
          subtitle: 'Особенности предмета',
          icon: Icons.stars,
          isDark: isDark,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildPropertiesList(
          context,
          (item.data['properties'] as List).map((e) => e.toString()).toList(),
          isDark,
        ),
      ],
    ];
  }
}
