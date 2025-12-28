import 'package:flutter/material.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/fantasy_decorations.dart';

/// Секция базовой информации (имя и уровень)
class BasicInfoSection extends StatelessWidget {
  final TextEditingController nameController;
  final int level;
  final ValueChanged<int> onLevelChanged;
  final bool isDark;

  const BasicInfoSection({
    super.key,
    required this.nameController,
    required this.level,
    required this.onLevelChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: AppStrings.basicInfo,
          subtitle: AppStrings.basicInfoSubtitle,
          icon: Icons.person,
          isDark: isDark,
        ),
        const SizedBox(height: 12),
        FantasyCard(
          isDark: isDark,
          padding: const EdgeInsets.all(20),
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
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 6,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      (isDark ? Colors.white : Colors.black).withOpacity(0.12),
                      (isDark ? Colors.white : Colors.black).withOpacity(0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (isDark ? Colors.white : Colors.black)
                        .withOpacity(0.18),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : Colors.white)
                          .withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Уровень',
                        style: AppStyles.bodySmall(isDark).copyWith(
                          fontSize: 12,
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
                    const SizedBox(height: 3),
                    Flexible(
                      child: Text(
                        '$level',
                        style: AppStyles.body(isDark).copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                          color: AppStyles.text(isDark),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 2),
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
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 32,
                              height: 32,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                gradient: level > 1
                                    ? LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppStyles.primary.withOpacity(0.25),
                                          AppStyles.primary.withOpacity(0.15),
                                        ],
                                      )
                                    : null,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: level > 1
                                      ? AppStyles.primary.withOpacity(0.3)
                                      : AppStyles.steel.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.remove,
                                color: level > 1
                                    ? AppStyles.primary
                                    : AppStyles.textSecondary(isDark),
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: level < 20
                                ? () => onLevelChanged(level + 1)
                                : null,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 32,
                              height: 32,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                gradient: level < 20
                                    ? LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppStyles.primary.withOpacity(0.25),
                                          AppStyles.primary.withOpacity(0.15),
                                        ],
                                      )
                                    : null,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: level < 20
                                      ? AppStyles.primary.withOpacity(0.3)
                                      : AppStyles.steel.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.add,
                                color: level < 20
                                    ? AppStyles.primary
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
