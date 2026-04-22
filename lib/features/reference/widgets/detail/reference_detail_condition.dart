import 'package:flutter/material.dart';

import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailCondition {
  ReferenceDetailCondition._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    if (!ReferenceDetailShared.hasData(item.data, 'effects') ||
        item.data['effects'] is! List) {
      return [];
    }

    final effects =
        (item.data['effects'] as List).map((e) => e.toString()).toList();
    return [
      SectionToolbar(
        title: 'Эффекты',
        subtitle: 'Воздействие состояния',
        icon: Icons.warning,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildListCard(context, effects, isDark),
    ];
  }
}
