import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import 'edit_profile_dialog.dart';

/// Карточка профиля пользователя
class UserProfileCard extends StatefulWidget {
  final bool isDark;
  final String username;
  final int? userId;
  final String role;
  final List<String> roles;
  final String? experience;
  final bool isMaster;

  const UserProfileCard({
    super.key,
    required this.isDark,
    required this.username,
    this.userId,
    required this.role,
    this.roles = const [],
    this.experience,
    required this.isMaster,
  });

  @override
  State<UserProfileCard> createState() => _UserProfileCardState();
}

class _UserProfileCardState extends State<UserProfileCard> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  void _showEditProfileDialog(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    showDialog(
      context: context,
      builder: (dialogContext) => EditProfileDialog(
        isDark: widget.isDark,
        currentUsername: widget.username,
        currentRoles: widget.roles,
        currentRealName: user?.realName,
        currentAge: user?.age,
        currentExperience: user?.experience,
      ),
    );
  }

  Future<void> _pickAndUploadAvatar() async {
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.imageTooLarge),
              backgroundColor: AppStyles.error,
            ),
          );
        }
        setState(() => _isUploading = false);
        return;
      }

      final base64Image = base64Encode(bytes);
      final avatarUrl = 'data:image/jpeg;base64,$base64Image';

      if (avatarUrl.length > 1.5 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.imageTooLargeAfterProcessing),
              backgroundColor: AppStyles.error,
            ),
          );
        }
        setState(() => _isUploading = false);
        return;
      }

      final auth = context.read<AuthProvider>();
      await auth.updateAvatar(avatarUrl);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.avatarUpdated),
          backgroundColor: AppStyles.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        final errorMessage = ErrorHandler.message(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppStyles.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final formatter = DateFormat('dd.MM.yyyy');
    return formatter.format(date);
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    final iconColor = AppStyles.textSecondary(isDark);
    final iconBgColor = isDark
        ? Colors.grey.shade800.withOpacity(0.5)
        : Colors.grey.shade200.withOpacity(0.5);
    final borderColor = isDark
        ? Colors.grey.shade700.withOpacity(0.5)
        : Colors.grey.shade300.withOpacity(0.5);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: borderColor,
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppStyles.textSecondary(isDark),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: AppStyles.text(isDark),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final avatarUrl = user?.avatarUrl;

    return FantasyCard(
      isDark: widget.isDark,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Декоративный контейнер для аватара с эффектом ткани
                Center(
                  child: GestureDetector(
                    onTap: _isUploading ? null : _pickAndUploadAvatar,
                    child: ClipPath(
                      clipper: FabricClipper(),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary
                                  .withOpacity(widget.isDark ? 0.25 : 0.2),
                              AppStyles.primary
                                  .withOpacity(widget.isDark ? 0.18 : 0.15),
                              AppStyles.primary
                                  .withOpacity(widget.isDark ? 0.25 : 0.2),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppStyles.primary.withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppStyles.primary.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                          ),
                          child: Stack(
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(36),
                                  gradient: avatarUrl == null
                                      ? LinearGradient(
                                          colors: [
                                            AppStyles.primary,
                                            AppStyles.primary.withOpacity(0.7),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : null,
                                  color: avatarUrl != null
                                      ? AppStyles.transparent
                                      : null,
                                  border: Border.all(
                                    color: AppStyles.primary.withOpacity(0.4),
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppStyles.primary.withOpacity(0.4),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: avatarUrl != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(36),
                                        child: Image.memory(
                                          base64Decode(avatarUrl.split(',')[1]),
                                          width: 120,
                                          height: 120,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Icon(
                                        widget.isMaster
                                            ? Icons.auto_fix_high
                                            : Icons.person,
                                        color: AppStyles.white,
                                        size: 60,
                                      ),
                              ),
                              if (_isUploading)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(36),
                                      color: AppStyles.black.withOpacity(0.6),
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                AppStyles.white),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppStyles.primary,
                                          AppStyles.primary.withOpacity(0.85),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: AppStyles.white, width: 3),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppStyles.primary
                                              .withOpacity(0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      size: 18,
                                      color: AppStyles.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Имя пользователя с декоративными элементами
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    CustomPaint(
                      size: const Size(16, 24),
                      painter: OrnamentPainter(
                        color: AppStyles.primary.withOpacity(0.4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        widget.username,
                        style: AppStyles.titleMedium(widget.isDark).copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppStyles.primary,
                          shadows: [
                            Shadow(
                              color: AppStyles.primary.withOpacity(0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (widget.userId != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.textSecondary(widget.isDark)
                                  .withOpacity(widget.isDark ? 0.2 : 0.15),
                              AppStyles.textSecondary(widget.isDark)
                                  .withOpacity(widget.isDark ? 0.15 : 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppStyles.textSecondary(widget.isDark)
                                .withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '#${widget.userId}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppStyles.textSecondary(widget.isDark),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 12),
                    CustomPaint(
                      size: const Size(16, 24),
                      painter: OrnamentPainter(
                        color: AppStyles.primary.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Бейджи ролей и опыта
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ...widget.roles.map((role) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppStyles.primary
                                    .withOpacity(widget.isDark ? 0.35 : 0.25),
                                AppStyles.primary
                                    .withOpacity(widget.isDark ? 0.25 : 0.15),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppStyles.primary.withOpacity(0.5),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppStyles.primary.withOpacity(0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                role == AppStrings.master
                                    ? Icons.stars
                                    : Icons.person_outline,
                                size: 16,
                                color: AppStyles.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                role,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppStyles.primary,
                                  shadows: [
                                    Shadow(
                                      color: AppStyles.primary.withOpacity(0.3),
                                      blurRadius: 2,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),
                    if (widget.experience != null &&
                        widget.experience!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.gold
                                  .withOpacity(widget.isDark ? 0.4 : 0.3),
                              AppStyles.gold
                                  .withOpacity(widget.isDark ? 0.3 : 0.2),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppStyles.gold.withOpacity(0.6),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppStyles.gold.withOpacity(0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_outline,
                              size: 16,
                              color: AppStyles.gold,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.experience!,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppStyles.gold,
                                shadows: [
                                  Shadow(
                                    color: AppStyles.gold.withOpacity(0.3),
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                // Дополнительная информация о профиле
                const SizedBox(height: 24),
                Builder(
                  builder: (context) {
                    final auth = context.watch<AuthProvider>();
                    final user = auth.user;
                    final hasAdditionalInfo = user?.realName != null ||
                        user?.age != null ||
                        user?.createdAt != null;

                    if (!hasAdditionalInfo) {
                      return const SizedBox.shrink();
                    }

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppStyles.textSecondary(widget.isDark)
                                .withOpacity(widget.isDark ? 0.15 : 0.08),
                            AppStyles.textSecondary(widget.isDark)
                                .withOpacity(widget.isDark ? 0.1 : 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppStyles.textSecondary(widget.isDark)
                              .withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (user?.realName != null &&
                              user!.realName!.isNotEmpty) ...[
                            _buildInfoRow(
                              icon: Icons.badge_outlined,
                              label: AppStrings.realName,
                              value: user.realName!,
                              isDark: widget.isDark,
                            ),
                            if (user.age != null || user.createdAt != null)
                              const SizedBox(height: 12),
                          ],
                          if (user?.age != null)
                            _buildInfoRow(
                              icon: Icons.cake_outlined,
                              label: AppStrings.age,
                              value: '${user!.age}',
                              isDark: widget.isDark,
                            ),
                          if (user?.age != null && user!.createdAt != null)
                            const SizedBox(height: 12),
                          if (user?.createdAt != null)
                            _buildInfoRow(
                              icon: Icons.calendar_today_outlined,
                              label: AppStrings.registrationDate,
                              value: _formatDate(user!.createdAt!),
                              isDark: widget.isDark,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: FantasyIconButton(
              icon: Icons.edit,
              onPressed: () => _showEditProfileDialog(context),
              tooltip: AppStrings.editProfile,
              isDark: widget.isDark,
              iconSize: 20,
              width: 40,
              height: 40,
            ),
          ),
        ],
      ),
    );
  }
}
