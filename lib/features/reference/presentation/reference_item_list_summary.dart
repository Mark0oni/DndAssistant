import '../../../core/constants/app_strings.dart';
import '../../../core/constants/reference_constants.dart';
import '../../../core/constants/reference_filter_data.dart';
import '../../../domain/models/reference/reference_item_model.dart';
import '../widgets/detail/reference_detail_shared.dart';

/// Данные для одного чипа метаданных в списке справочника
class ReferenceListMetadataChipData {
  const ReferenceListMetadataChipData({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

/// Единая сводка для карточки элемента в списке (подзаголовок + метаданные)
class ReferenceItemListSummary {
  ReferenceItemListSummary._();

  /// Дополнительная строка под названием (краткий контекст)
  static String? subtitleLine(ReferenceItem item, String resolvedCategoryId) {
    final desc = item.description.trim();

    switch (resolvedCategoryId) {
      case ReferenceConstants.categorySpells:
        final school = item.data['school']?.toString().trim();
        final ct = item.data['castingTime']?.toString().trim();
        final parts = <String>[];
        if (school != null && school.isNotEmpty) {
          parts.add(ReferenceDetailShared.formatHumanReadableText(school));
        }
        if (ct != null && ct.isNotEmpty) {
          parts.add(ReferenceDetailShared.formatHumanReadableText(ct));
        }
        if (parts.isNotEmpty) {
          return parts.join(' · ');
        }
        return _truncate(desc, 120);
      case ReferenceConstants.categoryMonsters:
        final size = item.data['size']?.toString().trim();
        final type = item.data['type']?.toString().trim();
        final alignment = item.data['alignment']?.toString().trim();
        final summaryParts = <String>[];
        if (size != null && size.isNotEmpty) {
          summaryParts.add(ReferenceDetailShared.formatHumanReadableText(size));
        }
        if (type != null && type.isNotEmpty) {
          summaryParts.add(ReferenceDetailShared.formatHumanReadableText(type));
        }
        if (alignment != null && alignment.isNotEmpty) {
          summaryParts
              .add(ReferenceDetailShared.formatHumanReadableText(alignment));
        }
        if (summaryParts.isNotEmpty) {
          return _truncate(summaryParts.join(', '), 96);
        }
        final cr = item.data['challengeRating']?.toString().trim();
        if (cr != null && cr.isNotEmpty) {
          return 'Рейтинг опасности: $cr';
        }
        return desc.isEmpty ? null : _truncate(desc, 96);
      case ReferenceConstants.categoryEquipment:
        return _truncate(desc, 120);
      case ReferenceConstants.categoryFeats:
        final pre = item.data['prerequisite']?.toString().trim();
        if (pre != null && pre.isNotEmpty) {
          return _truncate(
            ReferenceDetailShared.formatHumanReadableText(pre),
            130,
          );
        }
        return _truncate(desc, 120);
      case ReferenceConstants.categoryConditions:
        final effects = item.data['effects'];
        if (effects is List && effects.isNotEmpty) {
          return 'Эффектов: ${effects.length}';
        }
        return desc.isEmpty ? null : _truncate(desc, 96);
      case ReferenceConstants.categoryBeginnerRules:
        final category = item.data['category']?.toString() ?? '';
        final order = item.data['learningOrder']?.toString() ?? '';
        final parts = <String>[];
        if (category.isNotEmpty) {
          parts.add(ReferenceFilterData.beginnerGroupLabel(category));
        }
        if (order.isNotEmpty) {
          parts.add('Шаг $order');
        }
        if (parts.isNotEmpty) {
          return parts.join(' · ');
        }
        return desc.isEmpty ? null : _truncate(desc, 110);
      default:
        return desc.isEmpty ? null : _truncate(desc, 100);
    }
  }

  /// Чипы для строки метаданных под описанием
  static List<ReferenceListMetadataChipData> metadataChips(
    ReferenceItem item,
    String resolvedCategoryId,
  ) {
    final chips = <ReferenceListMetadataChipData>[];

    switch (resolvedCategoryId) {
      case ReferenceConstants.categorySpells:
        final level = item.data['level'];
        if (level != null) {
          chips.add(ReferenceListMetadataChipData(
            label: AppStrings.levelShort,
            value: level.toString(),
          ));
        }
        final school = item.data['school'];
        if (school != null && school.toString().isNotEmpty) {
          chips.add(ReferenceListMetadataChipData(
            label: AppStrings.schoolShort,
            value: ReferenceDetailShared.formatHumanReadableText(
                school.toString()),
          ));
        }
        break;
      case ReferenceConstants.categoryMonsters:
        final cr = item.data['challengeRating'];
        if (cr != null && cr.toString().isNotEmpty) {
          chips.add(ReferenceListMetadataChipData(
            label: AppStrings.challengeRatingShort,
            value: cr.toString(),
          ));
        }
        final size = item.data['size']?.toString();
        if (size != null && size.isNotEmpty) {
          chips.add(ReferenceListMetadataChipData(
            label: AppStrings.referenceSize,
            value: ReferenceDetailShared.formatHumanReadableText(size),
          ));
        }
        break;
      case ReferenceConstants.categoryEquipment:
        final type = item.data['type'];
        if (type != null && type.toString().isNotEmpty) {
          final typeText = type.toString();
          final localized = ReferenceFilterData.getEquipmentTypeRu(typeText) ??
              ReferenceDetailShared.formatHumanReadableText(typeText);
          chips.add(ReferenceListMetadataChipData(
            label: AppStrings.typeShort,
            value: localized,
          ));
        }
        break;
      case ReferenceConstants.categoryFeats:
        final pre = item.data['prerequisite'];
        if (pre != null && pre.toString().trim().isNotEmpty) {
          chips.add(ReferenceListMetadataChipData(
            label: AppStrings.referencePrerequisitesTitle,
            value: _truncate(
              ReferenceDetailShared.formatHumanReadableText(pre.toString()),
              48,
            ),
          ));
        }
        break;
      case ReferenceConstants.categoryConditions:
        final effects = item.data['effects'];
        if (effects is List && effects.isNotEmpty) {
          chips.add(ReferenceListMetadataChipData(
            label: AppStrings.referenceEffectsTitle,
            value: '${effects.length}',
          ));
        }
        break;
      case ReferenceConstants.categoryBeginnerRules:
        final category = item.data['category']?.toString() ?? '';
        if (category.isNotEmpty && category != 'all') {
          chips.add(ReferenceListMetadataChipData(
            label: 'Тема',
            value: ReferenceFilterData.beginnerGroupLabel(category),
          ));
        }
        if (item.data['hasExamples'] == true) {
          chips.add(const ReferenceListMetadataChipData(
            label: 'Примеры',
            value: 'есть',
          ));
        }
        if (item.data['source']?.toString() == 'open5e') {
          chips.add(const ReferenceListMetadataChipData(
            label: 'Источник',
            value: 'Open5e',
          ));
        }
        break;
      default:
        break;
    }

    return chips;
  }

  static String _truncate(String text, int maxLen) {
    final t = text.trim();
    if (t.length <= maxLen) return t;
    return '${t.substring(0, maxLen).trim()}…';
  }
}
