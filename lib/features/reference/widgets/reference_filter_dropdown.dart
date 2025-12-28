import 'package:flutter/material.dart';
import '../../../core/theme/app_styles.dart';

/// Переиспользуемый dropdown для фильтров
class ReferenceFilterDropdown<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final bool isDark;

  const ReferenceFilterDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppStyles.card(isDark),
        borderRadius: AppStyles.borderRadiusSmallValue,
        border: Border.all(
          color: AppStyles.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: DropdownButton<T?>(
        value: value,
        hint: Text(hint, style: AppStyles.bodySmall(isDark)),
        items: items,
        onChanged: onChanged,
        underline: const SizedBox.shrink(),
        isDense: true,
        style: AppStyles.bodySmall(isDark),
      ),
    );
  }
}

