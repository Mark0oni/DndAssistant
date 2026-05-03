import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';

/// Настройки кампании (после создания)
class SessionSettingsScreen extends StatefulWidget {
  final Session session;

  const SessionSettingsScreen({
    super.key,
    required this.session,
  });

  @override
  State<SessionSettingsScreen> createState() => _SessionSettingsScreenState();
}

class _SessionSettingsScreenState extends State<SessionSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  bool _allowJoinByCode = false;
  int _maxPlayers = 5;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.session.name);
    _descriptionController =
        TextEditingController(text: widget.session.description ?? '');
    _allowJoinByCode = widget.session.allowJoinByCode;
    _maxPlayers = widget.session.maxPlayers.clamp(1, 8);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<SessionProvider>();
    final ok = await provider.updateSession(
      id: widget.session.id,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      allowJoinByCode: _allowJoinByCode,
      maxPlayers: _maxPlayers,
    );
    if (!mounted) return;
    if (!ok) {
      context.showAppToast(
        provider.error ?? AppStrings.saveError,
        kind: AppToastKind.error,
      );
      return;
    }
    AppMessenger.popRouteAndShow(
      context,
      message: AppStrings.save,
      kind: AppToastKind.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;
    final sessionProvider = context.watch<SessionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const MarqueeText(text: AppStrings.edit),
        leading: IconButton(
          icon: const Icon(AppStyles.navigationBackIcon),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingScreen,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionToolbar(
                  title: AppStrings.edit,
                  subtitle: widget.session.name,
                  icon: Icons.settings_outlined,
                  isDark: isDark,
                ),
                AppSpacing.gap12,
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  padding: AppSpacing.large,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _nameController,
                        label: AppStrings.sessionName,
                        hint: AppStrings.enterSessionName,
                        prefixIcon: Icons.title,
                        isDark: isDark,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppStrings.enterSessionName;
                          }
                          return null;
                        },
                      ),
                      AppSpacing.gap12,
                      AppTextField(
                        controller: _descriptionController,
                        label: AppStrings.sessionDescription,
                        hint: AppStrings.sessionDescriptionHint,
                        prefixIcon: Icons.description_outlined,
                        maxLines: 4,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                AppSpacing.gap16,
                AppSurface(
                  isDark: isDark,
                  variant: AppSurfaceVariant.card,
                  padding: AppSpacing.large,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: AppSpacing.tiny,
                            decoration: BoxDecoration(
                              color: AppStyles.primaryAccent(isDark)
                                  .withOpacity(isDark ? 0.14 : 0.10),
                              borderRadius: AppRadii.largeRadius,
                            ),
                            child: Icon(
                              _allowJoinByCode
                                  ? Icons.public
                                  : Icons.lock_outline,
                              color: AppStyles.primaryAccent(isDark),
                              size: 22,
                            ),
                          ),
                          AppSpacing.w12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _allowJoinByCode
                                      ? AppStrings.public
                                      : AppStrings.private,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppStyles.text(isDark),
                                  ),
                                ),
                                AppSpacing.gap4,
                                Text(
                                  AppStrings.allowJoinByCode,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppStyles.textSecondary(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _allowJoinByCode,
                            onChanged: sessionProvider.isLoading
                                ? null
                                : (v) => setState(() => _allowJoinByCode = v),
                            activeColor: AppStyles.primaryAccent(isDark),
                          ),
                        ],
                      ),
                      AppSpacing.gap16,
                      Text(
                        AppStrings.lobbyPlayersMaxLabel
                            .replaceAll('{max}', '$_maxPlayers'),
                        style: AppStyles.body(isDark).copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      AppSpacing.gap8,
                      Slider(
                        value: _maxPlayers.toDouble(),
                        min: 1,
                        max: 8,
                        divisions: 7,
                        label: '$_maxPlayers',
                        onChanged: sessionProvider.isLoading
                            ? null
                            : (v) => setState(() => _maxPlayers = v.round()),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gap20,
                AppButton(
                  label: AppStrings.save,
                  icon: Icons.check,
                  onPressed: sessionProvider.isLoading ? null : _save,
                  isLoading: sessionProvider.isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

