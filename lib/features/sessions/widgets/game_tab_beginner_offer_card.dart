import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surface.dart';

/// Блок-предложение заглянуть в справочник для пользователя с опытом «Новичок»
class GameTabBeginnerOfferCard extends StatelessWidget {
  final bool isDark;
  final VoidCallback onOpenReference;
  final VoidCallback onStay;

  const GameTabBeginnerOfferCard({
    super.key,
    required this.isDark,
    required this.onOpenReference,
    required this.onStay,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.subtle,
      padding: AppSpacing.medium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.menu_book_outlined,
                color: AppStyles.primaryAccent(isDark),
                size: 26,
              ),
              AppSpacing.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.campaignEntryBeginnerOfferTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppStyles.text(isDark),
                          ),
                    ),
                    AppSpacing.gap8,
                    Text(
                      AppStrings.campaignEntryBeginnerOfferSubtitle,
                      style: AppStyles.bodySmall(isDark).copyWith(
                        color: AppStyles.textSecondary(isDark),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gap12,
          AppButton(
            label: AppStrings.campaignEntryBeginnerOpenReference,
            icon: Icons.arrow_forward_rounded,
            onPressed: onOpenReference,
            isFullWidth: true,
            type: AppButtonType.primary,
          ),
          AppSpacing.gap8,
          AppButton(
            label: AppStrings.campaignEntryBeginnerStay,
            onPressed: onStay,
            isFullWidth: true,
            type: AppButtonType.secondaryOutlined,
          ),
        ],
      ),
    );
  }
}
