import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../domain/models/chat/conversation_ref.dart';
import '../../chat/screens/chat_screen.dart';
import '../../profile/widgets/user_profile_header.dart';

/// Модальный лист профиля пользователя, который может не быть в друзьях
/// Внешне повторяет карточку профиля друга, но без действий “удалить из друзей”
class PeerProfileSheet extends StatelessWidget {
  final bool isDark;
  final int? userId;
  final String username;
  final String? avatarUrl;
  final String? firebaseUid;
  final bool isMaster;

  const PeerProfileSheet({
    super.key,
    required this.isDark,
    required this.userId,
    required this.username,
    required this.avatarUrl,
    required this.firebaseUid,
    required this.isMaster,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final maxH = MediaQuery.sizeOf(context).height * 0.92;

    final myUid = FirebaseAuth.instance.currentUser?.uid;
    final peerUid = firebaseUid?.trim();
    final canChat = myUid != null &&
        myUid.isNotEmpty &&
        peerUid != null &&
        peerUid.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadii.large),
            ),
            child: ColoredBox(
              color: AppStyles.background(isDark),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: AppSpacing.screen,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                      const SizedBox(height: AppSpacing.sheetHandleToContentGap),
                      AppSurface(
                        isDark: isDark,
                        variant: AppSurfaceVariant.card,
                        padding: AppSpacing.large,
                        child: UserProfileHeader(
                          isDark: isDark,
                          username: username,
                          userId: userId,
                          isMaster: isMaster,
                          avatarUrl: avatarUrl,
                          isUploadingAvatar: false,
                          allowAvatarEdit: false,
                          onAvatarTap: () {},
                          allowEdit: false,
                          onEditTap: () {},
                          roles: const <String>[],
                          role: null,
                          experience: null,
                          showPendingRolePlaceholder: false,
                          stats: const [],
                        ),
                      ),
                      AppSpacing.gap16,
                      AppButton(
                        label: AppStrings.friendProfileSendMessage,
                        icon: Icons.chat_bubble_outline,
                        isFullWidth: true,
                        type: AppButtonType.positive,
                        onPressed: canChat
                            ? () {
                                final conversation =
                                    ConversationRef.dmByFirebaseUids(
                                  uidA: myUid,
                                  uidB: peerUid,
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      conversation: conversation,
                                      memberUserIds: [
                                        if (userId != null) userId!,
                                      ],
                                      title: username,
                                      dmPeerUserId: userId,
                                    ),
                                  ),
                                );
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

