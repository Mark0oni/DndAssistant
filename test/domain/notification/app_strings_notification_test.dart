import 'package:dnd_assistant/core/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppStrings notification templates', () {
    test('формирует текст приглашения', () {
      final text = AppStrings.notificationInviteBody(
        inviter: 'Мастер',
        session: 'Темный лес',
      );
      expect(text, 'Мастер приглашает вас в кампанию - Темный лес');
    });

    test('формирует текст DM-уведомления', () {
      final text = AppStrings.notificationChatDmBody('Рейнджер');
      expect(text, 'Рейнджер отправил вам сообщение');
    });

    test('формирует текст группового уведомления', () {
      final text = AppStrings.notificationChatCampaignBody('Трон дракона');
      expect(text, 'Новое сообщение в кампании - Трон дракона');
    });
  });
}
