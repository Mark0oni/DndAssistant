import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../reference/widgets/detail/reference_detail_shared.dart';
import 'character_creation_theory_supplement_formatted.dart';
import 'character_creation_theory_supplement_service.dart'
    show TheorySupplementPreviewOutcome;

/// Карточка превью, сноска под ней и кнопка «полный текст» — один вид для создания и детального листа
Widget buildTheorySupplementOutcomePanel({
  required BuildContext context,
  required TheorySupplementPreviewOutcome outcome,
  required String? fullTranslatedRu,
  required bool loadingFull,
  required String? fullLoadError,
  required VoidCallback onRequestFullTranslated,
  required bool isDark,
  required Color accent,
  required Color goldEmphasis,
}) {
  final fullTrimmed = fullTranslatedRu?.trim();
  final previewTrimmed = outcome.textRu?.trim();
  final resolvedBody = (fullTrimmed != null && fullTrimmed.isNotEmpty)
      ? fullTrimmed
      : (previewTrimmed ?? '');
  final hasBody = resolvedBody.isNotEmpty;
  final showExpandUi =
      outcome.canLoadFull && (fullTrimmed == null || fullTrimmed.isEmpty);

  if (!hasBody && !showExpandUi) {
    return ReferenceDetailShared.buildTextCard(
      context,
      AppStrings.characterCreationTheorySupplementaryUnavailable,
      isDark,
      accentColor: accent,
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (hasBody)
        CharacterCreationTheorySupplementFormatted.buildCard(
          context: context,
          raw: resolvedBody,
          isDark: isDark,
          accent: accent,
          emphasisColor: goldEmphasis,
        ),
      if (fullTrimmed == null &&
          previewTrimmed != null &&
          previewTrimmed.isNotEmpty) ...[
        AppSpacing.gap8,
        Text(
          AppStrings.characterCreationTheorySupplementaryFootnote,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppStyles.textTertiary(isDark),
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
      if (showExpandUi) ...[
        AppSpacing.gap12,
        if (fullLoadError != null) ...[
          Text(
            fullLoadError,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppStyles.warning(isDark),
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
          ),
          AppSpacing.gap8,
        ],
        if (loadingFull)
          Row(
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accent.withValues(
                    alpha: isDark ? 0.9 : 0.85,
                  ),
                ),
              ),
              AppSpacing.w12,
              Expanded(
                child: Text(
                  AppStrings.characterCreationTheorySupplementaryLoadingFullHint,
                  style: AppStyles.bodySmall(isDark).copyWith(
                    color: AppStyles.textSecondary(isDark),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )
        else
          AppAccentScope(
            enabled: true,
            accentColor: accent,
            child: AppButton(
              label: AppStrings.characterCreationTheorySupplementaryLoadFullButton,
              type: AppButtonType.accentOutlined,
              isFullWidth: true,
              onPressed: onRequestFullTranslated,
            ),
          ),
      ],
    ],
  );
}
