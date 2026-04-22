/// Статус прочтения отправленного сообщения.
enum ChatReadReceiptStatus {
  sent,
  read,
}

/// Сводная информация о прочтении сообщения.
class ChatReadReceipt {
  final ChatReadReceiptStatus status;
  final int readByCount;

  const ChatReadReceipt({
    required this.status,
    required this.readByCount,
  });
}

