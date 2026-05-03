import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/texts/app/character/character_creation_theory_texts.dart';
import '../../../core/constants/texts/app/character/character_sheet_theory_texts.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/character_creation_sheet_styles.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/scroll_to_top_button.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../core/widgets/theory_key_highlights.dart';
import 'theory_highlight_facts.dart';
import '../../../providers/theme_provider.dart';
import '../../reference/widgets/detail/reference_detail_shared.dart';
import 'character_creation_theory_supplement_service.dart'
    show TheorySupplementPreviewOutcome;
import 'character_sheet_theory_kind.dart';
import 'character_sheet_theory_supplement_service.dart';
import 'theory_supplement_outcome_panel.dart';

/// Подсказка по блокам листа (оформление как лист теории при создании персонажа)
class CharacterSheetTheorySheet extends StatefulWidget {
  final CharacterSheetTheoryKind kind;

  const CharacterSheetTheorySheet({super.key, required this.kind});

  static Future<void> show(
    BuildContext context, {
    required CharacterSheetTheoryKind kind,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppStyles.transparent,
      showDragHandle: false,
      isDismissible: true,
      enableDrag: true,
      builder: (ctx) => CharacterSheetTheorySheet(kind: kind),
    );
  }

  @override
  State<CharacterSheetTheorySheet> createState() =>
      _CharacterSheetTheorySheetState();
}

class _CharacterSheetTheorySheetState extends State<CharacterSheetTheorySheet> {
  final ScrollController _bodyScroll = ScrollController();
  final CharacterSheetTheorySupplementService _supplementService =
      CharacterSheetTheorySupplementService();
  late final Future<TheorySupplementPreviewOutcome> _previewFuture =
      _supplementService.loadPreview(widget.kind);

  bool _loadingFull = false;
  String? _fullTextRu;
  String? _fullLoadError;
  bool _loadedAdditional = false;

  @override
  void dispose() {
    _bodyScroll.dispose();
    super.dispose();
  }

  Future<void> _loadFullTranslated() async {
    if (_loadingFull) return;
    setState(() {
      _loadingFull = true;
      _fullLoadError = null;
    });
    final ru = await _supplementService.loadFullTranslated(widget.kind);
    if (!mounted) return;
    setState(() {
      _loadingFull = false;
      if (ru != null && ru.trim().isNotEmpty) {
        _fullTextRu = ru.trim();
        _loadedAdditional = true;
      } else {
        _fullLoadError =
            AppStrings.characterCreationTheorySupplementaryFullLoadFailed;
      }
    });
  }

  List<Widget> _buildSupplementLayers(
    BuildContext context,
    bool isDark,
    Color accent,
    Color goldEmphasis,
  ) {
    return [
      SectionToolbar(
        title: AppStrings.characterCreationTheorySupplementaryTitle,
        subtitle: AppStrings.characterCreationTheorySupplementarySubtitle,
        icon: Icons.auto_stories_outlined,
        isDark: isDark,
        accentColor: accent,
      ),
      AppStyles.spacingSmall,
      FutureBuilder<TheorySupplementPreviewOutcome>(
        future: _previewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return AppSurface(
              isDark: isDark,
              variant: AppSurfaceVariant.card,
              padding: AppSpacing.large,
              child: Row(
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
                      AppStrings.characterCreationTheorySupplementaryLoading,
                      style: AppStyles.bodySmall(isDark).copyWith(
                        color: AppStyles.textSecondary(isDark),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return ReferenceDetailShared.buildTextCard(
              context,
              AppStrings.characterCreationTheorySupplementaryUnavailable,
              isDark,
              accentColor: accent,
            );
          }
          final outcome = snapshot.data ??
              TheorySupplementPreviewOutcome(null, canLoadFull: false);
          return buildTheorySupplementOutcomePanel(
            context: context,
            outcome: outcome,
            fullTranslatedRu: _fullTextRu,
            loadingFull: _loadingFull,
            fullLoadError: _fullLoadError,
            onRequestFullTranslated: _loadFullTranslated,
            isDark: isDark,
            accent: accent,
            goldEmphasis: goldEmphasis,
          );
        },
      ),
    ];
  }

  List<Widget> _buildLayers(BuildContext context, bool isDark, Color accent) {
    switch (widget.kind) {
      case CharacterSheetTheoryKind.skills:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.skillsLeadTitle,
            subtitle: CharacterSheetTheoryTexts.skillsLeadSubtitle,
            icon: Icons.psychology,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.skillsBullets,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          ReferenceDetailShared.buildTextCard(
            context,
            CharacterSheetTheoryTexts.skillsDeepNote,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          ReferenceDetailShared.buildTextCard(
            context,
            CharacterCreationTheoryTexts.abilitiesModifierBlock,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterCreationTheoryTexts.abilitiesAbbreviationsEmphasisBullets,
            isDark,
            accentColor: accent,
          ),
        ];

      case CharacterSheetTheoryKind.attacks:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.attacksLeadTitle,
            subtitle: CharacterSheetTheoryTexts.attacksLeadSubtitle,
            icon: Icons.sports_martial_arts,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.attacksBullets,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          ReferenceDetailShared.buildTextCard(
            context,
            CharacterSheetTheoryTexts.attacksDeepNote,
            isDark,
            accentColor: accent,
          ),
        ];

      case CharacterSheetTheoryKind.magic:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.magicLeadTitle,
            subtitle: CharacterSheetTheoryTexts.magicLeadSubtitle,
            icon: Icons.auto_awesome,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.magicBullets,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          ReferenceDetailShared.buildTextCard(
            context,
            CharacterSheetTheoryTexts.magicDeepNote,
            isDark,
            accentColor: accent,
          ),
        ];

      case CharacterSheetTheoryKind.inventory:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.inventoryLeadTitle,
            subtitle: CharacterSheetTheoryTexts.inventoryLeadSubtitle,
            icon: Icons.backpack,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.inventoryBullets,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          ReferenceDetailShared.buildTextCard(
            context,
            CharacterSheetTheoryTexts.inventoryDeepNote,
            isDark,
            accentColor: accent,
          ),
        ];

      case CharacterSheetTheoryKind.battleStats:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.battleStatsLeadTitle,
            subtitle: CharacterSheetTheoryTexts.battleStatsLeadSubtitle,
            icon: Icons.monitor_heart_outlined,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.battleStatsBullets,
            isDark,
            accentColor: accent,
          ),
        ];

      case CharacterSheetTheoryKind.savingThrows:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.savingThrowsLeadTitle,
            subtitle: CharacterSheetTheoryTexts.savingThrowsLeadSubtitle,
            icon: Icons.save,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.savingThrowsBullets,
            isDark,
            accentColor: accent,
          ),
        ];

      case CharacterSheetTheoryKind.conditions:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.conditionsLeadTitle,
            subtitle: CharacterSheetTheoryTexts.conditionsLeadSubtitle,
            icon: Icons.medical_services,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.conditionsBullets,
            isDark,
            accentColor: accent,
          ),
        ];

      case CharacterSheetTheoryKind.proficiencyAndPassive:
        return [
          SectionToolbar(
            title: CharacterSheetTheoryTexts.proficiencyPassiveLeadTitle,
            subtitle:
                CharacterSheetTheoryTexts.proficiencyPassiveLeadSubtitle,
            icon: Icons.remove_red_eye_outlined,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsSheet.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            CharacterSheetTheoryTexts.proficiencyPassiveBullets,
            isDark,
            accentColor: accent,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final maxH = MediaQuery.sizeOf(context).height *
        CharacterCreationSheetStyles.sheetMaxHeightFraction;
    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categoryBeginnerRules,
      isDark,
    ).accent;

    final goldEmphasis = AppStyles.gold(isDark);

    final borderColor =
        isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    const padScreen = AppSpacing.screen;
    final wideLayout = MediaQuery.sizeOf(context).width >= 600;

    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadii.large),
            ),
            child: ColoredBox(
              color: AppStyles.background(isDark),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        margin: AppSpacing.sheetHandleMarginTop,
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: borderColor,
                          borderRadius:
                              const BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: Scrollbar(
                              controller: _bodyScroll,
                              child: SingleChildScrollView(
                                controller: _bodyScroll,
                                padding: EdgeInsets.only(
                                  left: padScreen.left,
                                  right: padScreen.right,
                                  bottom:
                                      padScreen.bottom + (wideLayout ? 56 : 0),
                                  top: AppSpacing.sheetHandleToContentGap,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ..._buildLayers(context, isDark, accent),
                                    AppStyles.spacingMedium,
                                    ..._buildSupplementLayers(
                                      context,
                                      isDark,
                                      accent,
                                      goldEmphasis,
                                    ),
                                    AppSpacing.gap24,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (_loadedAdditional)
                            Positioned(
                              right: padScreen.right,
                              bottom: padScreen.bottom + 8,
                              child: AppAccentScope(
                                enabled: true,
                                accentColor: accent,
                                child: ScrollToTopButton(
                                  controller: _bodyScroll,
                                  isDark: isDark,
                                  showAfterOffset: 160,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
