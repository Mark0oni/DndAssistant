import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/friend_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/chat_inbox_provider.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../domain/models/friend/friend_model.dart';
import 'friend_tile.dart';

/// Карточка со списком друзей
class FriendsListCard extends StatefulWidget {
  final bool isDark;
  final VoidCallback? onAddFriend;

  const FriendsListCard({
    super.key,
    required this.isDark,
    this.onAddFriend,
  });

  @override
  State<FriendsListCard> createState() => _FriendsListCardState();
}

class _FriendsListCardState extends State<FriendsListCard> {
  bool _onlineOnly = false;
  String _lastInboxSyncKey = '';

  /// Сегменты в цветах приложения (primary / пергаментные нейтрали)
  ButtonStyle _filterSegmentStyle(bool isDark) {
    return ButtonStyle(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppStyles.primaryAccent(isDark);
        }
        return AppStyles.overlayColor(isDark, isDark ? 0.12 : 0.08);
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppStyles.white;
        }
        return AppStyles.text(isDark);
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BorderSide(color: AppStyles.primaryAccent(isDark), width: 1.5);
        }
        return BorderSide(
          color: AppStyles.textSecondary(isDark).withOpacity(0.4),
          width: 1,
        );
      }),
      textStyle: WidgetStateProperty.all(
        AppStyles.bodySmall(isDark).copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _headerRow({
    required BuildContext context,
    required int count,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final gray = AppStyles.textSecondary(widget.isDark);
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: gray.withOpacity(widget.isDark ? 0.2 : 0.15),
            borderRadius: AppRadii.smallRadius,
            border: Border.all(
              color: gray.withOpacity(0.3),
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(Icons.people, color: gray, size: 20),
        ),
        AppSpacing.w12,
        Expanded(
          child: Text(
            AppStrings.friends,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: AppStyles.text(widget.isDark),
            ),
          ),
        ),
        Container(
          padding: AppSpacing.symmetricH12V6,
          decoration: BoxDecoration(
            color: gray.withOpacity(widget.isDark ? 0.16 : 0.1),
            borderRadius: AppRadii.pillRadius,
            border: Border.all(
              color: gray.withOpacity(0.35),
              width: 1,
            ),
          ),
          child: Text(
            '$count',
            style: AppStyles.bodySmall(widget.isDark).copyWith(
              color: gray,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (widget.onAddFriend != null) ...[
          AppSpacing.w8,
          FantasyIconButton(
            icon: Icons.add,
            onPressed: widget.onAddFriend,
            tooltip: AppStrings.addFriend,
            isDark: widget.isDark,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Consumer<FriendProvider>(
      builder: (context, provider, child) {
        final friends = provider.friends;
        final auth = context.watch<AuthProvider>();
        final inbox = context.read<ChatInboxProvider>();
        final syncKey = '${auth.userId ?? 'none'}|'
            '${friends.map((f) => f.id).toList()..sort()}';
        if (syncKey != _lastInboxSyncKey) {
          _lastInboxSyncKey = syncKey;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            inbox.setCurrentUser(auth.userId);
            inbox.syncFriends(friends);
          });
        }
        final onlineFriends = friends
            .where((f) => f.presence == FriendPresence.online)
            .toList();
        final visibleFriends =
            _onlineOnly ? onlineFriends : friends;

        if ((provider.isInitialLoading || provider.isLoading) &&
            friends.isEmpty) {
          return AppSurface(
            isDark: isDark,
            variant: AppSurfaceVariant.card,
            padding: AppStyles.paddingMedium,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (provider.hasError && friends.isEmpty) {
          return ErrorDisplayWidget(
            message: provider.error ?? AppStrings.error,
            onRetry: () =>
                context.read<FriendProvider>().loadAll(force: true),
            isDark: isDark,
          );
        }

        if (friends.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                padding: AppStyles.paddingMedium,
                child: _headerRow(context: context, count: friends.length),
              ),
              AppSpacing.gap12,
              EmptyState(
                icon: Icons.people_outline,
                title: AppStrings.noFriends,
                isDark: isDark,
                padding: EdgeInsets.zero,
              ),
            ],
          );
        }

        return AppSurface(
          isDark: isDark,
          variant: AppSurfaceVariant.card,
          padding: AppStyles.paddingMedium,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _headerRow(context: context, count: friends.length),
              if (provider.friendsPartialError != null ||
                  provider.incomingPartialError != null ||
                  provider.outgoingPartialError != null) ...[
                AppSpacing.gap8,
                Container(
                  padding: AppSpacing.symmetricH12V8,
                  decoration: BoxDecoration(
                    color: AppStyles.warning(isDark)
                        .withValues(alpha: isDark ? 0.18 : 0.1),
                    borderRadius: AppRadii.smallRadius,
                    border: Border.all(
                      color: AppStyles.warning(isDark).withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    AppStrings.partialDataWarning,
                    style: AppStyles.bodySmall(isDark).copyWith(
                      color: AppStyles.warning(isDark),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              if (provider.isRefreshing) ...[
                AppSpacing.gap8,
                LinearProgressIndicator(
                  minHeight: 2,
                  color: AppStyles.primaryAccent(isDark),
                  backgroundColor:
                      AppStyles.primaryAccent(isDark).withOpacity(0.2),
                ),
              ],
              AppSpacing.gap8,
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(AppStrings.friendsFilterAll),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(AppStrings.friendsFilterOnline),
                  ),
                ],
                selected: {_onlineOnly},
                onSelectionChanged: (Set<bool> next) {
                  if (next.isEmpty) return;
                  setState(() => _onlineOnly = next.first);
                },
                showSelectedIcon: false,
                style: _filterSegmentStyle(isDark),
              ),
              AppSpacing.gap12,
              if (visibleFriends.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      AppStrings.noFriendsOnline,
                      textAlign: TextAlign.center,
                      style: AppStyles.body(isDark).copyWith(
                        color: AppStyles.textSecondary(isDark),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                ...visibleFriends.map(
                  (friend) => FriendTile(
                    friend: friend,
                    isDark: isDark,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
