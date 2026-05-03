import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/game_tab_entry_notifier.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/expandable_section.dart';
import '../../../core/constants/app_strings.dart';
import 'edit_profile_dialog.dart';
import 'user_profile_header.dart';
import 'user_profile_details.dart';
import 'profile_stats_row.dart';

/// Карточка профиля пользователя
class UserProfileCard extends StatefulWidget {
  final bool isDark;
  final String username;
  final int? userId;
  final String role;
  final List<String> roles;
  final String? experience;
  final bool isMaster;
  final bool allowEdit;
  final bool allowAvatarEdit;
  final int? friendsCount;
  final int? charactersCount;

  const UserProfileCard({
    super.key,
    required this.isDark,
    required this.username,
    this.userId,
    required this.role,
    this.roles = const [],
    this.experience,
    required this.isMaster,
    this.allowEdit = true,
    this.allowAvatarEdit = true,
    this.friendsCount,
    this.charactersCount,
  });

  @override
  State<UserProfileCard> createState() => _UserProfileCardState();
}

class _UserProfileCardState extends State<UserProfileCard> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;
  bool _detailsExpanded = false;

  void _showEditProfileDialog(BuildContext context) {
    if (!widget.allowEdit) return;
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    showDialog(
      context: context,
      builder: (dialogContext) => EditProfileDialog(
        isDark: widget.isDark,
        currentUsername: widget.username,
        currentEmail: user?.email ?? '',
        currentRoles: widget.roles,
        currentRealName: user?.realName,
        currentAge: user?.age,
        currentExperience: user?.experience,
      ),
    );
  }

  Future<void> _pickAndUploadAvatar() async {
    if (!widget.allowAvatarEdit) return;
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 60,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (image == null) return;

      setState(() => _isUploading = true);

      final bytes = await image.readAsBytes();

      const maxSizeBytes = 1024 * 1024;
      if (bytes.length > maxSizeBytes) {
        if (mounted) {
          context.showAppToast(
            AppStrings.imageTooLarge,
            kind: AppToastKind.error,
          );
        }
        setState(() => _isUploading = false);
        return;
      }

      final base64Image = base64Encode(bytes);
      final avatarUrl = 'data:image/jpeg;base64,$base64Image';

      if (avatarUrl.length > 1.5 * 1024 * 1024) {
        if (mounted) {
          context.showAppToast(
            AppStrings.imageTooLargeAfterProcessing,
            kind: AppToastKind.error,
          );
        }
        setState(() => _isUploading = false);
        return;
      }

      final auth = context.read<AuthProvider>();
      await auth.updateAvatar(avatarUrl);

      if (!mounted) return;

      context.showAppToast(
        AppStrings.avatarUpdated,
        kind: AppToastKind.success,
      );
    } catch (e) {
      if (mounted) {
        context.showAppToast(
          ErrorHandler.message(e),
          kind: AppToastKind.error,
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();
    final gameTabGate = context.watch<GameTabEntryNotifier>();
    final pendingRolePlaceholder =
        gameTabGate.entryCompletedForCurrentUser != true;
    final user = auth.user;
    final avatarUrl = user?.avatarUrl;
    final hasDetails = (user?.realName != null && user!.realName!.isNotEmpty) ||
        user?.age != null ||
        user?.createdAt != null;

    return AppSurface(
      isDark: widget.isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UserProfileHeader(
            isDark: widget.isDark,
            username: widget.username,
            userId: widget.userId,
            isMaster: pendingRolePlaceholder ? false : widget.isMaster,
            avatarUrl: avatarUrl,
            isUploadingAvatar: _isUploading,
            allowAvatarEdit: widget.allowAvatarEdit,
            onAvatarTap: _pickAndUploadAvatar,
            allowEdit: widget.allowEdit,
            onEditTap: () => _showEditProfileDialog(context),
            roles: widget.roles,
            role: user?.role,
            experience: widget.experience,
            showPendingRolePlaceholder: pendingRolePlaceholder,
            stats: [
              if (widget.friendsCount != null)
                UserProfileStat(
                  label: AppStrings.friends,
                  value: widget.friendsCount!,
                ),
              if (widget.charactersCount != null)
                UserProfileStat(
                  label: AppStrings.characters,
                  value: widget.charactersCount!,
                ),
            ],
          ),
          if (hasDetails) ...[
            AppSpacing.gap18,
            ExpandableSection(
              isExpanded: _detailsExpanded,
              onToggle: () =>
                  setState(() => _detailsExpanded = !_detailsExpanded),
              title: Text(
                AppStrings.details,
                style: textTheme.titleSmall?.copyWith(
                  color: AppStyles.text(widget.isDark),
                  fontWeight: FontWeight.w900,
                ),
              ),
              child: UserProfileDetails(
                isDark: widget.isDark,
                realName: user?.realName,
                age: user?.age,
                createdAt: user?.createdAt,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
