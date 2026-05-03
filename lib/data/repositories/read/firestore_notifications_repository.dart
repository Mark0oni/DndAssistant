import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/models/notification/app_notification_model.dart';
import '../../../domain/models/notification/app_notification_type_model.dart';
import 'firestore_read_paths.dart';

/// Read-side repository for notification projections
class FirestoreNotificationsRepository {
  final FirebaseFirestore _db;

  FirestoreNotificationsRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _notificationsCol(int userId) =>
      _db.collection(FirestoreReadPaths.notifications(userId));

  Stream<List<AppNotification>> watchNotifications({required int userId}) {
    final controller = StreamController<List<AppNotification>>();

    List<AppNotification> baseItems = const [];
    List<AppNotification> chatItems = const [];

    void emitMerged() {
      final merged = <AppNotification>[
        ...baseItems,
        ...chatItems,
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (!controller.isClosed) {
        controller.add(merged);
      }
    }

    final baseSub = _notificationsCol(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        baseItems = snapshot.docs
            .map((doc) => _notificationFromDoc(doc.id, doc.data()))
            .toList(growable: false);
        emitMerged();
      },
      onError: (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      },
    );

    final collector = _ChatNotificationCollector(
      db: _db,
      userId: userId,
      onUpdate: (items) {
        chatItems = items;
        emitMerged();
      },
      onError: (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      },
    )..start();

    controller.onCancel = () async {
      await baseSub.cancel();
      await collector.dispose();
    };

    return controller.stream;
  }

  AppNotification _notificationFromDoc(
    String docId,
    Map<String, dynamic> data,
  ) {
    return AppNotification.fromMap({
      'id': docId,
      'type': data['type'],
      'title': data['title'],
      'body': data['body'],
      'data': {
        if (data['relatedSessionId'] != null)
          'related_session_id': '${data['relatedSessionId']}',
        if (data['relatedUserId'] != null)
          'related_user_id': '${data['relatedUserId']}',
        if (data['requesterName'] != null)
          'requester_name': '${data['requesterName']}',
        if (data['inviterName'] != null)
          'inviter_name': '${data['inviterName']}',
        if (data['sessionName'] != null)
          'session_name': '${data['sessionName']}',
      },
      'created_at': _readDateTime(data['createdAt'])?.toIso8601String(),
      'status': data['isRead'] == true ? 'read' : 'unread',
    });
  }
}

class _ChatNotificationCollector {
  _ChatNotificationCollector({
    required FirebaseFirestore db,
    required int userId,
    required void Function(List<AppNotification>) onUpdate,
    required void Function(Object, StackTrace) onError,
  })  : _db = db,
        _userId = userId,
        _onUpdate = onUpdate,
        _onError = onError;

  final FirebaseFirestore _db;
  final int _userId;
  final void Function(List<AppNotification>) _onUpdate;
  final void Function(Object, StackTrace) _onError;

  final Map<String, _ConversationState> _states =
      <String, _ConversationState>{};
  final Map<int, String> _sessionNameCache = <int, String>{};
  final Set<int> _loadingSessionNames = <int>{};

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _conversationUidSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _conversationIdSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userPrefSub;
  bool _globalDnd = false;
  final Map<String, Set<String>> _conversationIdsBySource =
      <String, Set<String>>{
    'uid': <String>{},
    'id': <String>{},
  };

  void start() {
    final userUid = FirestoreReadPaths.runtimeUidForUserId(_userId);

    _userPrefSub = _db.collection('users').doc(userUid).snapshots().listen(
      (doc) {
        final data = doc.data() ?? const <String, dynamic>{};
        _globalDnd = _readGlobalDnd(data);
        _emit();
      },
      onError: (e, st) => _onError(e, st),
    );

    _conversationUidSub = _db
        .collection('conversations')
        .where('memberUids', arrayContains: userUid)
        .snapshots()
        .listen(
      (snap) {
        _reconcileConversationQuery(source: 'uid', docs: snap.docs);
      },
      onError: (_, __) {},
    );

    _conversationIdSub = _db
        .collection('conversations')
        .where('memberUserIds', arrayContains: _userId)
        .snapshots()
        .listen(
      (snap) {
        _reconcileConversationQuery(source: 'id', docs: snap.docs);
      },
      onError: (_, __) {
        // Некоторые документы старого формата могут не иметь memberUserIds
        // Мягко игнорируем, т.к. основной поток работает через memberUids
      },
    );
  }

  void _reconcileConversationQuery({
    required String source,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  }) {
    final userUid = FirestoreReadPaths.runtimeUidForUserId(_userId);
    final sourceSet = _conversationIdsBySource[source] ?? <String>{};
    final incomingIds = docs.map((d) => d.id).toSet();

    for (final staleId
        in sourceSet.where((id) => !incomingIds.contains(id)).toList()) {
      sourceSet.remove(staleId);
      final stillReferenced =
          _conversationIdsBySource.values.any((set) => set.contains(staleId));
      if (!stillReferenced) {
        _states.remove(staleId)?.dispose();
      }
    }

    for (final doc in docs) {
      final data = doc.data();
      final conversationId = doc.id;
      sourceSet.add(conversationId);
      final existing = _states[conversationId];
      if (existing == null) {
        _states[conversationId] = _ConversationState(
          db: _db,
          conversationId: conversationId,
          userId: _userId,
          userUid: userUid,
          onChanged: _emit,
          onError: _onError,
        )..updateConversationData(data);
      } else {
        existing.updateConversationData(data);
      }
    }

    _conversationIdsBySource[source] = sourceSet;
    _emit();
  }

  bool _readGlobalDnd(Map<String, dynamic> data) {
    final v = data['doNotDisturb'] ??
        data['dnd'] ??
        data['do_not_disturb'] ??
        data['doNotDisturbChat'];
    if (v == true) return true;
    if (v is String) {
      final s = v.toLowerCase().trim();
      if (s == 'true' || s == '1' || s == 'yes') return true;
    }
    if (v is num && v != 0) return true;
    return false;
  }

  void _emit() {
    final items = <AppNotification>[];
    for (final state in _states.values) {
      final n = _buildNotification(state);
      if (n != null) items.add(n);
    }
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _onUpdate(items);
  }

  AppNotification? _buildNotification(_ConversationState s) {
    if (s.muted) return null;
    if (s.unreadCount <= 0) return null;
    final latest = s.latestUnreadMessage;
    if (latest == null) return null;

    final senderName = _resolveSenderName(latest.senderName);
    final isCampaign = s.type == 'campaign';
    final adventure = _resolveAdventureName(s);
    final body = _composeChatBody(
      isCampaign: isCampaign,
      senderName: senderName,
      adventureName: adventure,
    );

    return AppNotification(
      id: 'chat_message:${s.conversationId}',
      type: AppNotificationType.chatMessage,
      title: AppStrings.notificationChatTitle,
      body: body,
      data: {
        'conversation_id': s.conversationId,
        'message_count': _globalDnd ? '0' : '${s.unreadCount}',
        'sender_name': senderName,
        'source_type': isCampaign ? 'campaign' : 'dm',
        if (latest.senderUserId != null)
          'related_user_id': '${latest.senderUserId}',
        if (isCampaign) 'session_name': adventure,
      },
      createdAt: latest.createdAt,
      status: AppNotificationStatus.unread,
    );
  }

  String _resolveAdventureName(_ConversationState s) {
    final cachedTitle = s.cachedAdventureName?.trim();
    if (cachedTitle != null &&
        cachedTitle.isNotEmpty &&
        cachedTitle.toLowerCase() != AppStrings.notificationAdventureFallback) {
      return cachedTitle;
    }

    final ids = <int>{
      if (s.sessionId != null) s.sessionId!,
      if (_parseSessionIdFromConversationId(s.conversationId) != null)
        _parseSessionIdFromConversationId(s.conversationId)!,
    };
    if (ids.isEmpty) return AppStrings.notificationAdventureFallback;

    for (final sessionId in ids) {
      final cached = _sessionNameCache[sessionId];
      if (cached != null && cached.trim().isNotEmpty) return cached.trim();
    }

    for (final sessionId in ids) {
      if (_loadingSessionNames.contains(sessionId)) continue;
      _loadingSessionNames.add(sessionId);
      final userUid = FirestoreReadPaths.runtimeUidForUserId(_userId);

      _db
          .collection('users')
          .doc(userUid)
          .collection('session_cards')
          .doc('$sessionId')
          .get()
          .then((doc) async {
        String resolved = '';
        final data = doc.data();
        resolved = (data?['title'] ?? data?['name'] ?? '').toString().trim();

        if (resolved.isEmpty) {
          try {
            final fallbackDoc =
                await _db.collection('sessions').doc('$sessionId').get();
            final fallbackData = fallbackDoc.data();
            resolved = (fallbackData?['name'] ?? '').toString().trim();
          } catch (_) {}
        }

        if (resolved.isNotEmpty) {
          _sessionNameCache[sessionId] = resolved;
          s.cachedAdventureName = resolved;
        }
        _loadingSessionNames.remove(sessionId);
        _emit();
      }).catchError((_) {
        _loadingSessionNames.remove(sessionId);
      });
    }
    return AppStrings.notificationAdventureFallback;
  }

  String _resolveSenderName(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return AppStrings.notificationGenericUserName;
    return trimmed;
  }

  String _composeChatBody({
    required bool isCampaign,
    required String senderName,
    required String adventureName,
  }) {
    if (isCampaign) {
      return AppStrings.notificationChatCampaignBody(adventureName);
    }
    return AppStrings.notificationChatDmBody(senderName);
  }

  int? _parseSessionIdFromConversationId(String conversationId) {
    if (!conversationId.startsWith('campaign_')) return null;
    return int.tryParse(conversationId.substring('campaign_'.length));
  }

  Future<void> dispose() async {
    await _conversationUidSub?.cancel();
    await _conversationIdSub?.cancel();
    await _userPrefSub?.cancel();
    for (final state in _states.values) {
      await state.dispose();
    }
    _states.clear();
  }
}

class _ConversationState {
  _ConversationState({
    required FirebaseFirestore db,
    required this.conversationId,
    required int userId,
    required String userUid,
    required this.onChanged,
    required this.onError,
  })  : _db = db,
        _userId = userId,
        _userUid = userUid {
    _bind();
  }

  final FirebaseFirestore _db;
  final String conversationId;
  final int _userId;
  final String _userUid;
  final void Function() onChanged;
  final void Function(Object, StackTrace) onError;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _prefSub;

  String type = 'dm';
  int? sessionId;
  String? cachedAdventureName;
  bool muted = false;
  List<_MessageLite> incomingMessages = const [];

  int get unreadCount {
    return incomingMessages
        .where((m) => !m.readByUserIds.contains(_userId))
        .length;
  }

  _MessageLite? get latestUnreadMessage {
    final unread = incomingMessages
        .where((m) => !m.readByUserIds.contains(_userId))
        .toList(growable: false);
    if (unread.isEmpty) return null;
    unread.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return unread.first;
  }

  void _bind() {
    _messagesSub = _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(80)
        .snapshots()
        .listen(
      (snap) {
        incomingMessages = snap.docs
            .map((doc) => _MessageLite.fromDoc(doc))
            .where((m) => m.senderUserId != null && m.senderUserId != _userId)
            .toList(growable: false);
        onChanged();
      },
      onError: (e, st) => onError(e, st),
    );

    _prefSub = _db
        .collection('users')
        .doc(_userUid)
        .collection('conversationPrefs')
        .doc(conversationId)
        .snapshots()
        .listen(
      (doc) {
        muted = doc.exists && (doc.data()?['muted'] == true);
        onChanged();
      },
      onError: (e, st) => onError(e, st),
    );
  }

  void updateConversationData(Map<String, dynamic> data) {
    type = (data['type'] ?? type).toString();
    final rawSessionId = data['campaignSessionId'];
    final parsedSessionId = rawSessionId is num
        ? rawSessionId.toInt()
        : int.tryParse('${rawSessionId ?? ''}');
    sessionId = parsedSessionId;

    final title = (data['title'] ?? data['name'] ?? data['campaignName'] ?? '')
        .toString()
        .trim();
    if (title.isNotEmpty) {
      cachedAdventureName = title;
    }
    onChanged();
  }

  Future<void> dispose() async {
    await _messagesSub?.cancel();
    await _prefSub?.cancel();
  }
}

class _MessageLite {
  const _MessageLite({
    required this.senderUserId,
    required this.senderName,
    required this.createdAt,
    required this.readByUserIds,
  });

  final int? senderUserId;
  final String senderName;
  final DateTime createdAt;
  final List<int> readByUserIds;

  factory _MessageLite.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final senderRaw = data['senderUserId'];
    final senderUserId = senderRaw is num
        ? senderRaw.toInt()
        : int.tryParse('${senderRaw ?? ''}');
    final senderName =
        (data['senderName'] ?? AppStrings.notificationGenericUserName)
            .toString();
    final createdAt = _readDateTime(data['createdAt']) ?? DateTime.now();
    final readByRaw = data['readByUserIds'];
    final readBy = (readByRaw is List)
        ? readByRaw
            .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
            .whereType<int>()
            .toList(growable: false)
        : const <int>[];
    return _MessageLite(
      senderUserId: senderUserId,
      senderName: senderName,
      createdAt: createdAt,
      readByUserIds: readBy,
    );
  }
}

DateTime? _readDateTime(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw);
  return null;
}
