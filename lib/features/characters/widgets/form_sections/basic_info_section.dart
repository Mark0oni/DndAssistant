import 'package:flutter/material.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/section_toolbar.dart';
import '../../../../core/widgets/app_surface.dart';
import '../../theory/character_creation_theory_help_button.dart';

/// Секция базовой информации (имя и уровень)
class BasicInfoSection extends StatelessWidget {
  final TextEditingController nameController;
  final int level;
  final ValueChanged<int> onLevelChanged;
  final bool isDark;

  /// Кнопка «?» показывает краткую теорию по блоку формы (если передана)
  final VoidCallback? onTheoryHelp;

  const BasicInfoSection({
    super.key,
    required this.nameController,
    required this.level,
    required this.onLevelChanged,
    required this.isDark,
    this.onTheoryHelp,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionToolbar(
          title: AppStrings.basicInfo,
          subtitle: AppStrings.basicInfoSubtitle,
          icon: Icons.person,
          isDark: isDark,
          headingAction: onTheoryHelp != null
              ? CharacterCreationTheoryHelpButton(
                  onPressed: onTheoryHelp!,
                  tooltipLabel:
                      AppStrings.characterCreationTheoryHelpTooltipBasicInfo,
                  isDark: isDark,
                )
              : null,
        ),
        AppSpacing.gap12,
        AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppStyles.paddingLarge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nameController,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: AppStrings.characterNameLabel,
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? AppStrings.enterName : null,
              ),
              AppSpacing.gap16,
              Container(
                padding: AppSpacing.levelStepperPanel,
                decoration: AppStyles.nestedTileDecoration(isDark),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.levelShort,
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppStyles.textSecondary(isDark),
                          height: 1.0,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppSpacing.gap3,
                    Flexible(
                      child: Text(
                        '$level',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                          color: AppStyles.text(isDark),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    AppSpacing.gap2,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: level > 1
                                ? () => onLevelChanged(level - 1)
                                : null,
                            borderRadius: AppRadii.pillRadius,
                            child: Container(
                              width: 32,
                              height: 32,
                              padding: AppSpacing.inkIconInsetMedium,
                              decoration: BoxDecoration(
                                color: level > 1
                                    ? AppStyles.primaryAccent(isDark)
                                        .withValues(alpha: 0.18)
                                    : Colors.transparent,
                                borderRadius: AppRadii.pillRadius,
                                border: Border.all(
                                  color: level > 1
                                      ? AppStyles.primaryAccent(isDark)
                                          .withValues(alpha: 0.3)
                                      : AppStyles.steel.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.remove,
                                color: level > 1
                                    ? AppStyles.primaryAccent(isDark)
                                    : AppStyles.textSecondary(isDark),
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                        AppSpacing.w8,
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: level < 20
                                ? () => onLevelChanged(level + 1)
                                : null,
                            borderRadius: AppRadii.pillRadius,
                            child: Container(
                              width: 32,
                              height: 32,
                              padding: AppSpacing.inkIconInsetMedium,
                              decoration: BoxDecoration(
                                color: level < 20
                                    ? AppStyles.primaryAccent(isDark)
                                        .withValues(alpha: 0.18)
                                    : Colors.transparent,
                                borderRadius: AppRadii.pillRadius,
                                border: Border.all(
                                  color: level < 20
                                      ? AppStyles.primaryAccent(isDark)
                                          .withValues(alpha: 0.3)
                                      : AppStyles.steel.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.add,
                                color: level < 20
                                    ? AppStyles.primaryAccent(isDark)
                                    : AppStyles.textSecondary(isDark),
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
