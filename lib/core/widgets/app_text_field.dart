import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

/// Общий виджет текстового поля с единым стилем
class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? minLines;
  final int? maxLines;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isDark;
  final bool enabled;
  final FocusNode? focusNode;
  final Color? accentColor;

  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.keyboardType,
    this.minLines,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    required this.isDark,
    this.enabled = true,
    this.focusNode,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
      enabled: enabled,
      focusNode: focusNode,
      decoration: AppStyles.inputDecoration(isDark).copyWith(
        focusedBorder: OutlineInputBorder(
          borderRadius: AppStyles.borderRadiusMediumValue,
          borderSide: BorderSide(
            color: accentColor ?? AppStyles.primaryAccent(isDark),
            width: 2.5,
          ),
        ),
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                color: accentColor ?? AppStyles.primaryAccent(isDark),
              )
            : null,
        suffixIcon: suffixIcon != null
            ? IconButton(
                icon: Icon(
                  suffixIcon,
                  color: accentColor ?? AppStyles.primaryAccent(isDark),
                ),
                onPressed: onSuffixTap,
              )
            : null,
      ),
    );
  }
}
