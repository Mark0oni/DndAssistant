import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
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
import 'character_creation_theory_kind.dart';
import 'character_creation_theory_supplement_service.dart';
import 'theory_supplement_outcome_panel.dart';

/// Нижний лист с теорией (оформление близко к справочнику «Основы»)
/// 
/// Шапку дубликат названия блока формы сознательно не показываем — её заменяют разделы внутри
class CharacterCreationTheorySheet extends StatefulWidget {
  final CharacterCreationTheoryKind kind;

  final String? selectedClassRu;

  const CharacterCreationTheorySheet({
    super.key,
    required this.kind,
    required this.selectedClassRu,
  });

  static Future<void> show(
    BuildContext context, {
    required CharacterCreationTheoryKind kind,
    String? selectedClassRu,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppStyles.transparent,
      showDragHandle: false,
      isDismissible: true,
      enableDrag: true,
      builder: (ctx) {
        return CharacterCreationTheorySheet(
          kind: kind,
          selectedClassRu:
              kind == CharacterCreationTheoryKind.raceAndClass ? selectedClassRu : null,
        );
      },
    );
  }

  @override
  State<CharacterCreationTheorySheet> createState() =>
      _CharacterCreationTheorySheetState();
}

class _CharacterCreationTheorySheetState
    extends State<CharacterCreationTheorySheet> {
  final CharacterCreationTheorySupplementService _supplementService =
      CharacterCreationTheorySupplementService();
  final ScrollController _bodyScroll = ScrollController();

  late final Future<TheorySupplementPreviewOutcome> _previewFuture;

  String? _fullRu;
  bool _loadingFull = false;
  String? _fullLoadError;

  @override
  void initState() {
    super.initState();
    _previewFuture = _supplementService.loadPreview(
      widget.kind,
      selectedClassRu: widget.selectedClassRu,
    );
  }

  @override
  void dispose() {
    _bodyScroll.dispose();
    super.dispose();
  }

  Future<void> _loadFullTranslated() async {
    setState(() {
      _loadingFull = true;
      _fullLoadError = null;
    });
    final ru = await _supplementService.loadFullTranslated(
      widget.kind,
      selectedClassRu: widget.selectedClassRu,
    );
    if (!mounted) return;
    setState(() {
      _loadingFull = false;
      if (ru != null && ru.trim().isNotEmpty) {
        _fullRu = ru.trim();
      } else {
        _fullLoadError =
            AppStrings.characterCreationTheorySupplementaryFullLoadFailed;
      }
    });
  }

  Widget _buildSupplementOutcome(
    BuildContext context,
    bool isDark,
    Color accent,
    Color goldEmphasis,
    TheorySupplementPreviewOutcome outcome,
  ) {
    return buildTheorySupplementOutcomePanel(
      context: context,
      outcome: outcome,
      fullTranslatedRu: _fullRu,
      loadingFull: _loadingFull,
      fullLoadError: _fullLoadError,
      onRequestFullTranslated: _loadFullTranslated,
      isDark: isDark,
      accent: accent,
      goldEmphasis: goldEmphasis,
    );
  }

  List<Widget> _buildStaticLayers(
    BuildContext context,
    bool isDark,
    Color accent,
  ) {
    switch (widget.kind) {
      case CharacterCreationTheoryKind.basicInfo:
        return [
          SectionToolbar(
            title: AppStrings.characterCreationTheoryBasicLeadTitle,
            subtitle: AppStrings.characterCreationTheoryBasicLeadSubtitle,
            icon: Icons.menu_book_outlined,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsCreation.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            AppStrings.characterCreationTheoryBasicBullets,
            isDark,
            accentColor: accent,
          ),
        ];
      case CharacterCreationTheoryKind.raceAndClass:
        return [
          SectionToolbar(
            title: AppStrings.characterCreationTheoryRaceLeadTitle,
            subtitle: AppStrings.characterCreationTheoryRaceLeadSubtitle,
            icon: Icons.groups_2_outlined,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsCreation.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            AppStrings.characterCreationTheoryRaceBullets,
            isDark,
            accentColor: accent,
          ),
        ];
      case CharacterCreationTheoryKind.abilities:
        return [
          SectionToolbar(
            title: AppStrings.characterCreationTheoryAbilitiesLeadTitle,
            subtitle: AppStrings.characterCreationTheoryAbilitiesLeadSubtitle,
            icon: Icons.fitness_center,
            isDark: isDark,
            accentColor: accent,
          ),
          AppStyles.spacingSmall,
          TheoryKeyHighlightsBlock(
            sectionLabel: TheoryHighlightSectionLabels.takeaway,
            facts: TheoryHighlightFactsCreation.forKind(widget.kind),
            isDark: isDark,
            accent: accent,
          ),
          AppStyles.spacingSmall,
          ReferenceDetailShared.buildListCard(
            context,
            AppStrings.characterCreationTheoryAbilitiesAbbrevBullets,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          ReferenceDetailShared.buildTextCard(
            context,
            AppStrings.characterCreationTheoryAbilitiesModifierBlock,
            isDark,
            accentColor: accent,
          ),
          AppStyles.spacingMedium,
          SectionToolbar(
            title: AppStrings.characterCreationTheoryAbilitiesDiceTitle,
            subtitle: AppStrings.characterCreationTheoryAbilitiesDiceNote,
            icon: Icons.casino_outlined,
            isDark: isDark,
            accentColor: accent,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final borderColor =
        isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final maxH =
        MediaQuery.sizeOf(context).height * CharacterCreationSheetStyles.sheetMaxHeightFraction;

    final accent = ReferenceDetailShared.categoryStyle(
      ReferenceConstants.categoryBeginnerRules,
      isDark,
    ).accent;

    final goldEmphasis = AppStyles.gold(isDark);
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
                                  bottom: padScreen.bottom + (wideLayout ? 56 : 0),
                                  top: AppSpacing.sheetHandleToContentGap,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ..._buildStaticLayers(context, isDark,
                                        accent),
                                    AppStyles.spacingMedium,
                                    SectionToolbar(
                                      title: AppStrings
                                          .characterCreationTheorySupplementaryTitle,
                                      subtitle: AppStrings
                                          .characterCreationTheorySupplementarySubtitle,
                                      icon: Icons.auto_stories_outlined,
                                      isDark: isDark,
                                      accentColor: accent,
                                    ),
                                    AppStyles.spacingSmall,
                                    FutureBuilder<TheorySupplementPreviewOutcome>(
                                      future: _previewFuture,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState !=
                                            ConnectionState.done) {
                                          return AppSurface(
                                            isDark: isDark,
                                            variant:
                                                AppSurfaceVariant.card,
                                            padding: AppSpacing.large,
                                            child: Row(
                                              children: [
                                                SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: accent.withValues(
                                                      alpha: isDark
                                                          ? 0.9
                                                          : 0.85,
                                                    ),
                                                  ),
                                                ),
                                                AppSpacing.w12,
                                                Expanded(
                                                  child: Text(
                                                    AppStrings
                                                        .characterCreationTheorySupplementaryLoading,
                                                    style: AppStyles.bodySmall(
                                                            isDark)
                                                        .copyWith(
                                                      color: AppStyles
                                                          .textSecondary(
                                                              isDark),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }
                                        if (snapshot.hasError) {
                                          return ReferenceDetailShared
                                              .buildTextCard(
                                            context,
                                            AppStrings
                                                .characterCreationTheorySupplementaryUnavailable,
                                            isDark,
                                            accentColor: accent,
                                          );
                                        }
                                        final outcome =
                                            snapshot.data ??
                                                TheorySupplementPreviewOutcome(
                                                  null,
                                                  canLoadFull: false,
                                                );
                                        return _buildSupplementOutcome(
                                          context,
                                          isDark,
                                          accent,
                                          goldEmphasis,
                                          outcome,
                                        );
                                      },
                                    ),
                                    AppSpacing.gap24,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: padScreen.right,
                            bottom: padScreen.bottom + 8,
                            child: AppAccentScope(
                              enabled: true,
                              accentColor: accent,
                              child: ScrollToTopButton(
                                controller: _bodyScroll,
                                isDark: isDark,
                                showAfterOffset: 200,
                                useAccentInLight: true,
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
