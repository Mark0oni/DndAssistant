import 'package:flutter/material.dart';

import '../../../../core/theme/app_styles.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../domain/models/reference/reference_item_model.dart';
import 'reference_detail_shared.dart';

class ReferenceDetailFeat {
  ReferenceDetailFeat._();

  static List<Widget> build(
      BuildContext context, ReferenceItem item, bool isDark) {
    if (!ReferenceDetailShared.hasData(item.data, 'prerequisite')) {
      return [];
    }

    return [
      SectionToolbar(
        title: 'Предварительные условия',
        subtitle: 'Требования для получения',
        icon: Icons.verified_user,
        isDark: isDark,
      ),
      AppStyles.spacingSmall,
      ReferenceDetailShared.buildTextCard(
        context,
        item.data['prerequisite'].toString(),
        isDark,
      ),
    ];
  }
}
