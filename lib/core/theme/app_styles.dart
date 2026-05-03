import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_radii.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'app_shadows.dart';

class AppStyles {
  // БАЗОВЫЕ ЦВЕТА
  /// Базовый красный бренда (светлая тема и наследуемые места)
  static const primary = AppColors.primary;

  /// Единый акцент для иконок, плашек и выделений: в тёмной теме совпадает с
  /// [ColorScheme.primary] и экраном настроек; предпочитайте его вместо [primary]
  /// в декоративных виджетах с параметром `isDark`
  static Color primaryAccent(bool isDark) => AppColors.primaryAccent(isDark);

  /// Акцент по [BuildContext] (без явного `isDark` в виджете)
  static Color primaryAccentOf(BuildContext context) =>
      primaryAccent(Theme.of(context).brightness == Brightness.dark);
  // Улучшенные цвета для светлой темы - более контрастные для лучшей читаемости
  // Светлая тема: "пергамент" вместо серого, чтобы считывалось как DnD
  static const backgroundLight = AppColors.backgroundLight;
  // Тёмная тема: базовая, как было в начале
  static const backgroundDark = AppColors.backgroundDark;
  static const cardLight = AppColors.cardLight; // Тёплый белый для карточек
  static const cardDark = AppColors.cardDark;
  // Улучшенные цвета текста для лучшего контраста и читаемости
  static const textLight =
      AppColors.textLight; // Более глубокий черный для лучшего контраста
  static const textDark = AppColors.textDark;
  static const textSecondaryLight = AppColors
      .textSecondaryLight; // Более темный серый для лучшей читаемости (gray-600)
  static const textSecondaryDark = AppColors.textSecondaryDark;
  // Дополнительные цвета для светлой темы
  static const textTertiaryLight = AppColors
      .textTertiaryLight; // Средний серый для вспомогательного текста (gray-500)
  static const borderLight =
      AppColors.borderLight; // Более заметная граница (gray-300)
  static const surfaceLight = AppColors.surfaceLight;
  // ЦВЕТА СТАТУСОВ
  static const error = AppColors.error; // Красный для ошибок
  /// Семантический зелёный «успех»: темнее в светлой теме, ярче в тёмной
  /// (текст, иконки, обводки на поверхностях)
  static Color success(bool isDark) => AppColors.successTone(isDark);

  /// Голубой индикатор «публичная кампания» на карточке списка
  static Color sessionListingPublicAccent(bool isDark) =>
      AppColors.sessionListingPublicAccent(isDark);

  /// Янтарь предупреждений с учётом темы (менее «канареечный», яснее отделён от золота)
  static Color warning(bool isDark) => AppColors.warningTone(isDark);

  static const info = AppColors.info; // Голубой для информации

  static Color _accentRedInDarkElseErrorLight(bool isDark) =>
      isDark ? AppColors.primaryAccent(isDark) : error;

  /// Деструктивные кнопки и пункты меню: в тёмной теме — [primaryAccent], в светлой — [error]
  static Color destructiveControlColor(bool isDark) =>
      _accentRedInDarkElseErrorLight(isDark);

  /// Красный игровой UI (модификаторы &lt; 0, провалы кубиков и т.д.): в тёмной теме — [primaryAccent]
  static Color gameHighlightRed(bool isDark) =>
      _accentRedInDarkElseErrorLight(isDark);

  // АКЦЕНТНЫЕ ЦВЕТА

  /// Золотой акцент интерфейса по теме (избранное в справочнике, журнал игры и т.д.)
  static Color gold(bool isDark) => AppColors.goldTone(isDark);

  /// Интерфейс вкладки «Кампании», лобби и активной сессии — тёплый медово-золотой акцент
  static Color campaignAccent(bool isDark) => AppColors.campaignAccent(isDark);

  /// Акценты режимов активной игры (переключатель режимов, шапка/иконки)
  static Color narrationAccent(bool isDark) => AppColors.narrationAccent(isDark);
  static Color actionsAccent(bool isDark) => AppColors.actionsAccent(isDark);
  static Color battleAccent(bool isDark) => AppColors.battleAccent(isDark);

  /// Акцент личного чата (если палитру с игрового стола не наследуем): брендовый красный
  static Color dmChatAccent(bool isDark) => AppColors.primaryAccent(isDark);

  static const parchmentStroke = AppColors.parchmentStroke;
  static const bronze = AppColors.bronze;
  static const steel = Color(0xFF71797E); // Стальной для вторичных элементов
  static const darkBlue = Color(0xFF1E3A8A); // Темно-синий для информации

  // БАЗОВЫЕ ЦВЕТА
  static const transparent = AppColors.transparent;
  static const white = AppColors.white;
  static const black = AppColors.black;

  /// Единая иконка «назад» (шеврон): [BackButton] и явные кнопки в AppBar
  static const IconData navigationBackIcon = Icons.chevron_left;

  // Устаревшие, но оставляем для обратной совместимости
  static Color green(bool isDark) => success(isDark);
  static Color orange(bool isDark) => warning(isDark);
  static const iconBackgroundLight =
      Color(0xFFF1E6D3); // Тёплый фон под иконки (пергамент)

  // ДИНАМИЧЕСКИЕ ЦВЕТА
  static Color themeIconColor(bool isDark) =>
      isDark ? gold(isDark) : Colors.grey.shade800;

  static Color overlayColor(bool isDark, double opacity) =>
      AppColors.overlay(isDark, opacity);

  static Color greyShade(int shade) => Colors.grey[shade] ?? Colors.grey;
  static Color background(bool isDark) => AppColors.background(isDark);
  static Color card(bool isDark) => AppColors.card(isDark);
  static Color text(bool isDark) => AppColors.text(isDark);
  static Color textSecondary(bool isDark) => AppColors.textSecondary(isDark);

  /// Ведущая иконка секции (квадрат слева от заголовка): нейтральный серый в любой теме
  static Color sectionLeadIconBackground(bool isDark) =>
      textSecondary(isDark).withOpacity(isDark ? 0.2 : 0.14);

  static Color sectionLeadIconBorder(bool isDark) =>
      textSecondary(isDark).withOpacity(isDark ? 0.38 : 0.32);

  static Color sectionLeadIconTint(bool isDark) => textSecondary(isDark);

  /// Полоса загрузки под AppBar: в тёмной теме — коралловый акцент на тёмной шапке;
  /// в светлой шапка красная ([primary]) — нужен светлый штрих для контраста
  static Color appBarProgressColor(bool isDark) =>
      isDark ? primaryAccent(isDark) : white;

  /// Трек под [LinearProgressIndicator] в AppBar (лёгкая «дорожка» под штрихом)
  static Color appBarProgressTrackColor(bool isDark) => isDark
      ? primaryAccent(isDark).withOpacity(0.22)
      : white.withOpacity(0.38);

  /// Иконки [AppBar]: светлая тема — [white] на красной шапке; тёмная — по умолчанию [white]
  /// Цветной акцент ([scopeAccent]) только при [useTintedIconsInDark] (экраны справочника)
  static Color appBarIconForeground(
    bool isDark,
    Color scopeAccent, {
    bool useTintedIconsInDark = false,
  }) =>
      isDark && useTintedIconsInDark ? scopeAccent : white;

  static Color textTertiary(bool isDark) => AppColors.textTertiary(isDark);

  /// Заливка вложенной плитки (сетки на листе, формы, дайс-тул и т.д.)
  /// Светлая тема: чуть теплее [cardLight], но заметно светлее [backgroundLight], чтобы не сливаться с фоном экрана
  static Color nestedTileFill(bool isDark, {Color? accent}) {
    if (accent != null) {
      return accent.withOpacity(isDark ? 0.14 : 0.10);
    }
    if (isDark) {
      return Colors.white.withOpacity(0.08);
    }
    return Color.alphaBlend(
      parchmentStroke.withOpacity(0.12),
      card(false),
    );
  }

  static Color nestedTileBorderColor(bool isDark, {Color? accent}) {
    if (accent != null) {
      return accent.withOpacity(0.28);
    }
    if (isDark) {
      return Colors.white.withOpacity(0.18);
    }
    return parchmentStroke.withOpacity(0.78);
  }

  static BoxDecoration nestedTileDecoration(
    bool isDark, {
    Color? accent,
    BorderRadius? borderRadius,
  }) {
    return BoxDecoration(
      color: nestedTileFill(isDark, accent: accent),
      borderRadius: borderRadius ?? borderRadiusSmallValue,
      border: Border.all(
        color: nestedTileBorderColor(isDark, accent: accent),
        width: 1,
      ),
    );
  }

  // ТЕКСТОВЫЕ СТИЛИ
  static TextStyle titleLarge(bool isDark) => AppTypography.titleLarge(isDark);

  static TextStyle titleMedium(bool isDark) =>
      AppTypography.titleMedium(isDark);

  static TextStyle body(bool isDark) => AppTypography.body(isDark);

  static TextStyle bodySecondary(bool isDark) =>
      AppTypography.bodySecondary(isDark);

  static TextStyle bodySmall(bool isDark) => AppTypography.bodySmall(isDark);

  static TextStyle caption(bool isDark) => AppTypography.caption(isDark);

  static TextStyle titleLargeBold(bool isDark) => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: isDark ? text(isDark) : AppColors.primaryAccent(false),
      );

  static TextStyle captionBold(bool isDark) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: textSecondary(isDark),
      );

  static TextStyle dialogSubtitleStyle(bool isDark) => TextStyle(
        fontSize: 13,
        color: white.withOpacity(0.9),
      );

  static TextStyle titleExtraLarge(bool isDark) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: isDark ? text(isDark) : AppColors.primaryAccent(false),
      );

  static TextStyle bodySmallSemiBold(bool isDark) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: textSecondary(isDark),
      );

  static TextStyle badgeText(bool isDark) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: text(isDark),
      );

  static TextStyle characterInitial(bool isDark) => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: AppColors.primaryAccent(isDark),
      );

  static TextStyle characterNameSmall(bool isDark) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
        color: AppColors.primaryAccent(isDark),
      );

  static TextStyle valueLarge(bool isDark) => TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w900,
        color: text(isDark),
      );

  static TextStyle bodyMediumBold(bool isDark) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: text(isDark),
      );

  static TextStyle bodySmallBold(bool isDark) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: textSecondary(isDark),
      );

  static TextStyle badge(bool isDark) => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: white,
      );

  static TextStyle dialogTitle(bool isDark) => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: white,
      );

  static TextStyle dialogSubtitle(bool isDark) => const TextStyle(
        fontSize: 13,
        color: white,
      );

  static TextStyle roleCardTitle(
          bool isDark, bool isSelected, bool isRequired) =>
      TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: isRequired
            ? warning(isDark)
            : isSelected
                ? white
                : text(isDark),
      );

  static TextStyle roleCardDescription(bool isDark, bool isSelected) =>
      TextStyle(
        fontSize: 13,
        color: isSelected ? white.withOpacity(0.9) : textSecondary(isDark),
      );

  static TextStyle appBarTitle(bool isDark) =>
      AppTypography.appBarTitle(isDark);

  static TextStyle button(bool isDark) => AppTypography.button(isDark);

  // ОТСТУПЫ
  static const paddingScreen = AppSpacing.screen;
  static const paddingLarge = AppSpacing.large;
  static const paddingMedium = AppSpacing.medium;
  static const paddingSmall = AppSpacing.small;
  static const paddingTiny = AppSpacing.tiny;
  static const paddingHorizontalMedium = AppSpacing.horizontalMedium;
  static const paddingHorizontalSmall = AppSpacing.horizontalSmall;
  static const paddingVerticalMedium = AppSpacing.verticalMedium;
  static const spacingSmall = AppSpacing.gap8;
  static const spacingMedium = AppSpacing.gap16;
  static const spacingLarge = AppSpacing.gap32;
  static const spacingWidthSmall = AppSpacing.w6;
  static const spacingWidthMedium = AppSpacing.w8;
  static const spacingWidthLarge = AppSpacing.w12;
  static const spacingWidthXLarge = AppSpacing.w16;
  static const spacingWidthXXLarge = AppSpacing.w24;
  static const spacingHeightTiny = AppSpacing.gap4;
  static const spacingHeightSmall = AppSpacing.gap6;
  static const spacingHeightMedium = AppSpacing.gap10;
  static const spacingHeightXLarge = AppSpacing.gap24;
  static const spacingHeightXXLarge = AppSpacing.gap32;
  static const paddingDialog = AppSpacing.dialog;
  static const paddingDialogContent = AppSpacing.dialogContent;
  static const paddingDialogBottom = AppSpacing.dialogBottom;
  static const paddingHorizontalBadge = AppSpacing.horizontalBadge;
  static const paddingBadgeSmall = AppSpacing.badgeSmall;

  // РАЗМЕРЫ И РАДИУСЫ
  static const double borderRadiusSmall = AppRadii.small;
  static const double borderRadiusMedium = AppRadii.medium;
  static const double borderRadiusLarge = AppRadii.large;
  // Строго три токена в имени темы — старые имена приведены к ближайшим ключам палитры
  static const double borderRadiusXLarge = AppRadii.large;
  static const double borderRadiusRound = AppRadii.large;
  static const double borderRadiusPill =
      AppRadii.pill; // «Таблетка» для бейджей

  // РАЗМЕРЫ КНОПОК
  static const double buttonMinHeight = 48.0;
  static const EdgeInsets buttonPadding =
      EdgeInsets.symmetric(horizontal: 18, vertical: 16);
  static const EdgeInsets buttonPaddingCompact =
      EdgeInsets.symmetric(horizontal: 12, vertical: 12);

  static BorderRadius get borderRadiusSmallValue => AppRadii.smallRadius;
  static BorderRadius get borderRadiusMediumValue => AppRadii.mediumRadius;
  static BorderRadius get borderRadiusLargeValue => AppRadii.largeRadius;
  static BorderRadius get borderRadiusXLargeValue => AppRadii.largeRadius;
  static BorderRadius get borderRadiusRoundValue => AppRadii.largeRadius;
  static BorderRadius get borderRadiusPillValue => AppRadii.pillRadius;

  // КНОПКИ
  /// Цвет подписи и обводки контурной кнопки в состоянии disabled (единый токен темы)
  static Color _outlineButtonDisabledForeground(bool isDark) =>
      textSecondary(isDark);

  // Внутренние функции для создания стилей с учетом темы
  static ButtonStyle _baseButtonStyle({
    required bool isDark,
    required Color backgroundColor,
    required Color foregroundColor,
    required BorderSide? side,
    required OutlinedBorder shape,
    required EdgeInsetsGeometry padding,
    required double elevation,
    required Color? shadowColor,
    Color? disabledBackgroundColor,
    Color? disabledForegroundColor,
  }) {
    final disabledFg =
        disabledForegroundColor ?? _outlineButtonDisabledForeground(isDark);
    final outlineSide = side;

    return ButtonStyle(
      minimumSize: WidgetStateProperty.all(
        const Size(0, buttonMinHeight),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return disabledBackgroundColor;
        }
        return backgroundColor;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return disabledFg;
        }
        return foregroundColor;
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return null;
        if (states.contains(WidgetState.pressed)) {
          return foregroundColor.withOpacity(isDark ? 0.18 : 0.12);
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return foregroundColor.withOpacity(isDark ? 0.12 : 0.08);
        }
        return null;
      }),
      elevation: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return 0;
        return elevation;
      }),
      shadowColor:
          shadowColor != null ? WidgetStateProperty.all(shadowColor) : null,
      shape: WidgetStateProperty.all(shape),
      padding: WidgetStateProperty.all(padding),
      side: outlineSide == null
          ? null
          : WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return BorderSide(
                  color: disabledFg,
                  width: outlineSide.width,
                );
              }
              return outlineSide;
            }),
      textStyle: WidgetStateProperty.all(button(isDark)),
    );
  }

  static ButtonStyle _buttonPrimaryStyle(bool isDark) => _baseButtonStyle(
        isDark: isDark,
        backgroundColor: AppColors.primaryAccent(isDark),
        foregroundColor: white,
        side: null,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        padding: buttonPadding,
        elevation: 0,
        shadowColor: null,
        disabledBackgroundColor:
            isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        disabledForegroundColor:
            isDark ? Colors.grey.shade600 : Colors.grey.shade600,
      );

  // Статические геттеры для обратной совместимости (используют светлую тему)
  /// Устаревший стиль «светлой» primary-кнопки; в UI берите [ThemeData.elevatedButtonTheme]
  static ButtonStyle get buttonPrimary => _buttonPrimaryStyle(false);

  static ButtonStyle get buttonPrimaryRound => _baseButtonStyle(
        isDark: false,
        backgroundColor: AppColors.primaryAccent(false),
        foregroundColor: white,
        side: null,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusRoundValue),
        padding: buttonPadding,
        elevation: 0,
        shadowColor: null,
        disabledBackgroundColor: Colors.grey.shade300,
        disabledForegroundColor: Colors.grey.shade600,
      );

  static ButtonStyle _buttonOutlinedStyle(bool isDark) => _baseButtonStyle(
        isDark: isDark,
        backgroundColor: transparent,
        foregroundColor: AppColors.primaryAccent(isDark),
        side: BorderSide(color: AppColors.primaryAccent(isDark), width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        padding: buttonPadding,
        elevation: 0,
        shadowColor: null,
        disabledBackgroundColor: transparent,
        disabledForegroundColor:
            isDark ? Colors.grey.shade600 : Colors.grey.shade400,
      );

  // Статический геттер для обратной совместимости (использует светлую тему)
  static ButtonStyle get buttonOutlined => _buttonOutlinedStyle(false);

  // Публичные геттеры для переиспользуемых стилей
  static ButtonStyle buttonText(bool isDark) => _buttonTextStyle(isDark);
  static ButtonStyle buttonDestructiveFilled(bool isDark) =>
      _buttonDestructiveFilledStyle(isDark);
  static ButtonStyle buttonDestructiveOutlined(bool isDark) =>
      _buttonDestructiveOutlinedStyle(isDark);

  static ButtonStyle buttonPositiveOutlined(bool isDark) =>
      _buttonPositiveOutlinedStyle(isDark);

  static ButtonStyle buttonPositiveFilled(bool isDark) =>
      _buttonPositiveFilledStyle(isDark);

  static ButtonStyle _buttonPositiveOutlinedStyle(bool isDark) =>
      _baseButtonStyle(
        isDark: isDark,
        backgroundColor: transparent,
        foregroundColor: success(isDark),
        side: BorderSide(color: success(isDark), width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        padding: buttonPadding,
        elevation: 0,
        shadowColor: null,
        disabledBackgroundColor: transparent,
        disabledForegroundColor:
            isDark ? Colors.grey.shade600 : Colors.grey.shade400,
      );

  static ButtonStyle _buttonPositiveFilledStyle(bool isDark) => _baseButtonStyle(
        isDark: isDark,
        backgroundColor: success(isDark),
        foregroundColor: white,
        side: null,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        padding: buttonPadding,
        elevation: 0,
        shadowColor: null,
        disabledBackgroundColor:
            isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        disabledForegroundColor:
            isDark ? Colors.grey.shade600 : Colors.grey.shade600,
      );

  // ЛОББИ: шапка кампании и действия с участниками

  /// Диаметр круга «часы / доступность» в шапке кампании лобби
  static const double lobbyCampaignMetaCircleSize = 36;

  /// Фон круга с часами/фазой в шапке кампании (нейтральный серый)
  static BoxDecoration lobbyCampaignMetaClockDecoration(bool isDark) =>
      BoxDecoration(
        shape: BoxShape.circle,
        color: sectionLeadIconBackground(isDark),
        border: Border.all(
          color: sectionLeadIconBorder(isDark),
          width: 1,
        ),
      );

  /// Цвет иконки часов/фазы в шапке кампании
  static Color lobbyCampaignMetaClockIconColor(bool isDark) =>
      textSecondary(isDark);

  /// Круг доступности: публичная кампания (планета, голубой акцент вкладки)
  static BoxDecoration lobbyCampaignMetaPlanetDecoration(bool isDark) =>
      BoxDecoration(
        shape: BoxShape.circle,
        color: campaignAccent(isDark).withOpacity(isDark ? 0.22 : 0.16),
        border: Border.all(
          color: campaignAccent(isDark).withOpacity(isDark ? 0.55 : 0.42),
          width: 1,
        ),
      );

  /// Круг доступности: приватная кампания (замок, золото темы)
  static BoxDecoration lobbyCampaignMetaLockDecoration(bool isDark) =>
      BoxDecoration(
        shape: BoxShape.circle,
        color: gold(isDark).withOpacity(isDark ? 0.18 : 0.12),
        border: Border.all(
          color: gold(isDark).withOpacity(isDark ? 0.55 : 0.42),
          width: 1,
        ),
      );

  static ButtonStyle _buttonTextStyle(bool isDark) => ButtonStyle(
        minimumSize: WidgetStateProperty.all(const Size(0, buttonMinHeight)),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? (isDark ? Colors.grey.shade600 : Colors.grey.shade400)
              : AppColors.primaryAccent(isDark),
        ),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          final accent = AppColors.primaryAccent(isDark);
          if (states.contains(WidgetState.pressed)) {
            return accent.withOpacity(isDark ? 0.18 : 0.12);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)) {
            return accent.withOpacity(isDark ? 0.12 : 0.08);
          }
          return null;
        }),
        padding: WidgetStateProperty.all(buttonPadding),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        ),
        textStyle: WidgetStateProperty.all(
          button(isDark).copyWith(color: AppColors.primaryAccent(isDark)),
        ),
      );

  static ButtonStyle _buttonDestructiveFilledStyle(bool isDark) =>
      _baseButtonStyle(
        isDark: isDark,
        backgroundColor: destructiveControlColor(isDark),
        foregroundColor: white,
        side: null,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
        padding: buttonPadding,
        elevation: 0,
        shadowColor: null,
        disabledBackgroundColor:
            isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        disabledForegroundColor:
            isDark ? Colors.grey.shade600 : Colors.grey.shade600,
      );

  static ButtonStyle _buttonDestructiveOutlinedStyle(bool isDark) {
    final accent = AppColors.primaryAccent(isDark);
    return _baseButtonStyle(
      isDark: isDark,
      backgroundColor: transparent,
      foregroundColor: accent,
      side: BorderSide(color: accent, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: borderRadiusMediumValue),
      padding: buttonPadding,
      elevation: 0,
      shadowColor: null,
      disabledBackgroundColor: transparent,
      disabledForegroundColor:
          isDark ? Colors.grey.shade600 : Colors.grey.shade400,
    );
  }

  // ПОЛЯ ВВОДА
  static InputDecoration inputDecoration(bool isDark) => InputDecoration(
        filled: true,
        fillColor: isDark ? card(isDark) : cardLight,
        border: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: isDark ? AppColors.borderDark : borderLight,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: isDark ? AppColors.borderDark : borderLight,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: AppColors.primaryAccent(isDark),
            width: 2.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: const BorderSide(color: error, width: 2.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: isDark ? Colors.grey.shade800 : borderLight.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      );

  // ТЕНИ
  // Улучшенные тени для светлой темы - более выраженные для лучшего контраста
  static List<BoxShadow> cardShadowLight = const <BoxShadow>[];

  static List<BoxShadow> cardShadowDark = AppShadows.card(true);

  static List<BoxShadow> cardShadow(bool isDark) => AppShadows.card(isDark);

  static List<BoxShadow> standardShadow(bool isDark) =>
      AppShadows.standard(isDark);

  static List<BoxShadow> primaryShadow(bool isDark) =>
      AppShadows.primary(isDark);

  static List<BoxShadow> get lightCardShadow => const <BoxShadow>[];

  // Статические геттеры для обратной совместимости (используют светлую тему)
  static List<BoxShadow> get standardShadowStatic => standardShadow(false);
  static List<BoxShadow> get primaryShadowStatic => primaryShadow(false);

  // ТЕМА ПРИЛОЖЕНИЯ
  static ThemeData getTheme(bool isDark) {
    final accent = AppColors.primaryAccent(isDark);
    final baseTextTheme = TextTheme(
      displayLarge: titleLarge(isDark).copyWith(fontSize: 28),
      displayMedium: titleLarge(isDark).copyWith(fontSize: 24),
      displaySmall: titleMedium(isDark).copyWith(fontSize: 24),
      headlineLarge: titleMedium(isDark).copyWith(fontSize: 28),
      headlineMedium: titleMedium(isDark).copyWith(fontSize: 24),
      headlineSmall: titleMedium(isDark).copyWith(fontSize: 20),
      titleMedium: titleMedium(isDark),
      titleLarge: titleMedium(isDark).copyWith(fontSize: 24),
      titleSmall: titleMedium(isDark).copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: body(isDark),
      bodyLarge: body(isDark).copyWith(fontSize: 16),
      bodySmall: bodySecondary(isDark).copyWith(fontSize: 14),
      labelMedium:
          bodySmall(isDark).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      labelSmall: bodySmall(isDark).copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: button(isDark).copyWith(fontSize: 16),
    );
    final unifiedTextTheme = GoogleFonts.interTextTheme(baseTextTheme);
    final colorScheme = ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: accent,
      onPrimary: white,
      secondary: accent.withOpacity(isDark ? 0.75 : 0.82),
      onSecondary: white,
      tertiary: gold(isDark),
      onTertiary: isDark ? white : const Color(0xFF2C2418),
      error: error,
      onError: white,
      surface: card(isDark),
      onSurface: text(isDark),
      surfaceContainerHighest: isDark ? const Color(0xFF1C1F28) : surfaceLight,
      outline: isDark ? AppColors.borderDark : parchmentStroke,
      outlineVariant:
          isDark ? const Color(0xFF232732) : parchmentStroke.withOpacity(0.65),
      shadow: isDark ? Colors.black : const Color(0xFF1A1D29).withOpacity(0.12),
      scrim: isDark
          ? Colors.black.withOpacity(0.5)
          : Colors.black.withOpacity(0.3),
      inverseSurface: isDark ? cardLight : cardDark,
      onInverseSurface: isDark ? textLight : textDark,
      inversePrimary: accent.withOpacity(0.22),
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      fontFamily: GoogleFonts.inter().fontFamily,
      primaryColor: accent,
      scaffoldBackgroundColor: background(isDark),
      brightness: isDark ? Brightness.dark : Brightness.light,
      useMaterial3: true,
      shadowColor: Colors.transparent,
      colorScheme: colorScheme,
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) => const Icon(navigationBackIcon),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? card(isDark) : primary,
        foregroundColor: isDark ? text(isDark) : Colors.white,
        elevation: 0,
        centerTitle: true,
        shadowColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? text(isDark) : Colors.white,
          size: 24,
        ),
        actionsIconTheme: IconThemeData(
          color: isDark ? text(isDark) : Colors.white,
        ),
        shape: isDark
            ? const Border(
                bottom: BorderSide(color: AppColors.borderDark, width: 1),
              )
            : null,
        titleTextStyle: titleMedium(isDark).copyWith(
          fontFamily: GoogleFonts.inter().fontFamily,
          color: isDark ? text(isDark) : Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w900,
        ),
      ),
      cardTheme: CardThemeData(
        color: card(isDark),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusLargeValue),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card(isDark),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusLargeValue),
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card(isDark),
        modalBackgroundColor: card(isDark),
        shape: RoundedRectangleBorder(borderRadius: borderRadiusLargeValue),
        showDragHandle: true,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary(isDark),
        textColor: text(isDark),
        titleTextStyle: body(isDark).copyWith(fontWeight: FontWeight.w700),
        subtitleTextStyle: bodySmall(isDark),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.borderDark : parchmentStroke,
        thickness: 1,
        space: 1,
      ),
      dividerColor: isDark ? AppColors.borderDark : parchmentStroke,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _buttonPrimaryStyle(isDark),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buttonOutlinedStyle(isDark),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _buttonTextStyle(isDark),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? card(isDark) : cardLight,
        border: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: isDark ? AppColors.borderDark : parchmentStroke,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: isDark ? AppColors.borderDark : parchmentStroke,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: AppColors.primaryAccent(isDark),
            width: 2.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: const BorderSide(color: error, width: 2.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.mediumRadius,
          borderSide: BorderSide(
            color: isDark
                ? Colors.grey.shade800
                : parchmentStroke.withOpacity(0.55),
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card(isDark),
        selectedItemColor: accent,
        unselectedItemColor: textSecondary(isDark),
        elevation: 0,
        selectedLabelStyle:
            caption(isDark).copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            caption(isDark).copyWith(fontWeight: FontWeight.w500),
        type: BottomNavigationBarType.fixed,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card(isDark),
        indicatorColor: accent.withOpacity(isDark ? 0.22 : 0.14),
        labelTextStyle: WidgetStateProperty.all(
          caption(isDark).copyWith(fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? accent : textSecondary(isDark),
            size: 24,
          );
        }),
        height: 64,
      ),
      textTheme: unifiedTextTheme,
      primaryTextTheme: unifiedTextTheme,
      // Дополнительные настройки для светлой темы
      splashColor: isDark ? accent.withOpacity(0.12) : primary.withOpacity(0.1),
      highlightColor:
          isDark ? accent.withOpacity(0.08) : primary.withOpacity(0.05),
      focusColor: accent.withOpacity(0.2),
      hoverColor: isDark ? Colors.white.withOpacity(0.05) : surfaceLight,
      // Настройки для IconTheme
      iconTheme: IconThemeData(
        color: isDark ? textDark : textLight,
        size: 24,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return isDark ? Colors.grey.shade600 : Colors.grey.shade400;
            }
            // Тёмная тема: как заголовок AppBar ([onSurface]), не красный [accent]
            return isDark ? colorScheme.onSurface : textSecondary(isDark);
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return accent.withOpacity(isDark ? 0.18 : 0.12);
            }
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return accent.withOpacity(isDark ? 0.12 : 0.08);
            }
            return null;
          }),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: WidgetStateProperty.all(true),
        thickness: WidgetStateProperty.all(5),
        radius: const Radius.circular(4),
        trackBorderColor: WidgetStateProperty.all(Colors.transparent),
        trackColor: WidgetStateProperty.all(
          isDark
              ? Colors.white.withOpacity(0.07)
              : AppColors.textLight.withOpacity(0.08),
        ),
        crossAxisMargin: 4,
        interactive: true,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          final a = accent;
          if (states.contains(WidgetState.dragged)) {
            return a.withOpacity(isDark ? 0.95 : 0.88);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)) {
            return a.withOpacity(isDark ? 0.8 : 0.72);
          }
          return a.withOpacity(isDark ? 0.58 : 0.52);
        }),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark
                ? accent.withOpacity(0.38)
                : primary.withOpacity(0.48);
          }
          return isDark ? Colors.grey.shade800 : Colors.grey.shade300;
        }),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? const Color(0xFFFFFBFC) : Colors.white;
          }
          return isDark ? Colors.grey.shade600 : Colors.grey.shade400;
        }),
        // M3 по умолчанию рисует контур трека из outline (на светлом фоне выглядит «коричневатым»)
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        trackOutlineWidth: WidgetStateProperty.all(0),
      ),
      // Настройки для ChipTheme
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? Colors.grey.shade800 : surfaceLight,
        deleteIconColor: textSecondary(isDark),
        labelStyle: bodySmall(isDark),
        side: BorderSide(color: overlayColor(isDark, 0.14)),
        shape: RoundedRectangleBorder(borderRadius: borderRadiusSmallValue),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }
}
