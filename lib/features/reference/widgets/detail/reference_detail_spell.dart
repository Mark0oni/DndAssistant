import 'package:flutter/material.dart';

import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailSpell {
  ReferenceDetailSpell._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    final info = <String, String>{};
    if (ReferenceDetailShared.hasData(item.data, 'level')) {
      info['Уровень'] = item.data['level'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'school')) {
      info['Школа'] = item.data['school'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'castingTime')) {
      info['Время накладывания'] = item.data['castingTime'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'range')) {
      info['Дистанция'] = item.data['range'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'components')) {
      info['Компоненты'] = item.data['components'].toString();
    }
    if (ReferenceDetailShared.hasData(item.data, 'duration')) {
      info['Длительность'] = item.data['duration'].toString();
    }
    if (item.data['concentration'] == 'yes') {
      info['Концентрация'] = 'Требуется';
    }
    if (item.data['ritual'] == 'yes') {
      info['Ритуал'] = 'Да';
    }

    return [
      SectionToolbar(
        title: 'Информация о заклинании',
        subtitle: 'Основные параметры',
        icon: Icons.auto_awesome,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildInfoGrid(context, info, isDark),
      if (ReferenceDetailShared.hasData(item.data, 'higherLevel')) ...[
        AppStyles.spacingMedium,
        SectionToolbar(
          title: 'На высших уровнях',
          subtitle: 'Усиленный эффект',
          icon: Icons.trending_up,
          isDark: isDark,
        ),
        AppStyles.spacingSmall,
        ReferenceDetailShared.buildTextCard(
          context,
          item.data['higherLevel'].toString(),
          isDark,
        ),
      ],
    ];
  }
}
