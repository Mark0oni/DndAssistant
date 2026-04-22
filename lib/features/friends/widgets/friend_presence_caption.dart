import 'package:intl/intl.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/models/friend/friend_model.dart';

/// Для строки в списке друзей: подсказка у значка без времени последнего визита.
String friendPresenceShortCaption(Friend friend) {
  return switch (friend.presence) {
    FriendPresence.online => AppStrings.online,
    FriendPresence.away => AppStrings.away,
    FriendPresence.offline => AppStrings.offline,
  };
}

/// Полный текст статуса (лист друга, подсказка на аватаре в sheet).
String friendPresenceCaption(Friend friend) {
  String formatLastSeen(DateTime dt) {
    final now = DateTime.now();
    final sameDay =
        now.year == dt.year && now.month == dt.month && now.day == dt.day;
    final fmt = DateFormat(sameDay ? 'HH:mm' : 'dd.MM HH:mm');
    return fmt.format(dt);
  }

  return switch (friend.presence) {
    FriendPresence.online => AppStrings.online,
    FriendPresence.away => AppStrings.away,
    FriendPresence.offline => friend.lastSeenAt != null
        ? '${AppStrings.lastSeenPrefix} ${formatLastSeen(friend.lastSeenAt!)}'
        : AppStrings.offline,
  };
}
