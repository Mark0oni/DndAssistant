import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_spacing.dart';

/// Переиспользуемый dropdown для фильтров
class ReferenceFilterDropdown<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final bool isDark;
  final Color? accentColor;

  const ReferenceFilterDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
    required this.isDark,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? AppStyles.primaryAccent(isDark);
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        highlightColor: accent.withOpacity(0.16),
        splashColor: accent.withOpacity(0.12),
        colorScheme: theme.colorScheme.copyWith(
          primary: accent,
          secondary: accent,
        ),
      ),
      child: Container(
        padding: AppSpacing.horizontalSmall,
        decoration: BoxDecoration(
          color: AppStyles.card(isDark),
          borderRadius: AppStyles.borderRadiusSmallValue,
          border: Border.all(
            color: accent.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: DropdownButton<T?>(
          value: value,
          hint: Text(
            hint,
            style:
                AppStyles.bodySmall(isDark).copyWith(color: accent.withOpacity(0.9)),
          ),
          items: items,
          onChanged: onChanged,
          dropdownColor: AppStyles.card(isDark),
          underline: const SizedBox.shrink(),
          iconEnabledColor: accent,
          isDense: true,
          style: AppStyles.bodySmall(isDark),
        ),
      ),
    );
  }
}

