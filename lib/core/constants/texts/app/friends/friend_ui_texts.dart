/// Строки экрана друзей
class FriendUiTexts {
  FriendUiTexts._();

  // Системные сообщения по заявкам
  static const String friendRequestAccepted = 'Запрос в друзья принят';
  static const String friendRequestRejected = 'Запрос в друзья отклонён';
  static const String friendRequestCancelled = 'Запрос в друзья отменён';
  static const String mutualFriends = 'Общие друзья';

  // Фильтры списка друзей
  static const String friendsFilterAll = 'Все';
  static const String friendsFilterOnline = 'В сети';
  static const String noFriendsOnline = 'Сейчас никто из друзей не в сети';
  static const String noFriends = 'Добавь первого друга';
  static const String avatarUpdated = 'Аватар обновлён';
  static const String avatar = 'Аватар';

  // Профиль друга и аватар
  static const String changeAvatar = 'Изменить аватар';
  static const String details = 'Подробности';
  static const String friendProfileSendMessage = 'Написать';
  static const String editProfile = 'Редактировать профиль';
  static const String addFriendTitle = 'Добавить друга';
  static const String friendRequestSendFailed =
      'Не удалось отправить заявку в друзья';
  static const String friendRemoveFailed =
      'Не удалось удалить пользователя из друзей';
  static const String addFriendSubtitle = 'По логину пользователя';
  static const String deleting = 'Удаление...';

  // Списки входящих / исходящих заявок
  static const String incomingRequests = 'Входящие заявки';
  static const String outgoingRequests = 'Исходящие заявки';
  static const String invalidFriendId = 'Неверный ID друга';
  static const String friendRemoved = '{name} удален из друзей';
  static const String userRemovedFromFriends = 'Пользователь удален из друзей';
  static const String friendLoginPlaceholder = 'Логин друга';
  static const String addFriendAlreadyFriend =
      'Этот пользователь уже у вас в друзьях';
  static const String addFriendAlreadyPending =
      'Заявка этому пользователю уже отправлена';
  static const String addFriendCannotAddSelf = 'Нельзя добавить себя в друзья';
}
