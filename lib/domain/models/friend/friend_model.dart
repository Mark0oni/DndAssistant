import 'dart:convert';

/// Статус заявки в друзья.
class FriendRequestStatus {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const declined = 'declined';
}

/// Статус присутствия друга.
enum FriendPresence { online, away, offline }

class Friend {
  final String id; // Составной id: "user_id_friend_id" или просто id друга
  final String username;
  final String? status; // статусы заявки: pending / accepted / declined
  final int? requestedById; // кто отправил заявку (для входящих заявок)
  final int? requestedToId; // кому отправлена заявка (для исходящих заявок)
  final String? role;
  final String? experience;
  final String? avatarUrl;
  final String? realName;
  final int? age;
  final DateTime? createdAt;
  final DateTime? lastSeenAt;
  final bool isOnline;
  final List<String> roles;

  /// Друзья, общие с текущим пользователем (заполняется в списке `/api/friends`).
  final int? mutualFriendsCount;
  final int? charactersCount;

  const Friend({
    required this.id,
    required this.username,
    this.status,
    this.requestedById,
    this.requestedToId,
    this.role,
    this.experience,
    this.avatarUrl,
    this.realName,
    this.age,
    this.createdAt,
    this.lastSeenAt,
    this.isOnline = false,
    List<String>? roles,
    this.mutualFriendsCount,
    this.charactersCount,
  }) : roles = roles ?? const [];

  FriendPresence get presence {
    final last = lastSeenAt;
    if (last == null) return FriendPresence.offline;
    final diff = DateTime.now().difference(last);
    if (diff <= const Duration(minutes: 5)) return FriendPresence.online;
    if (diff <= const Duration(minutes: 20)) return FriendPresence.away;
    return FriendPresence.offline;
  }

  factory Friend.fromMap(Map<String, dynamic> map) {
    // ID может быть строкой (составной) или числом (для обратной совместимости)
    final idValue = map['id'];
    final idString = idValue is String
        ? idValue
        : idValue is num
            ? idValue.toString()
            : idValue.toString();

    // Парсим created_at
    DateTime? createdAt;
    if (map['created_at'] != null) {
      try {
        if (map['created_at'] is String) {
          createdAt = DateTime.parse(map['created_at']);
        } else if (map['created_at'] is DateTime) {
          createdAt = map['created_at'] as DateTime;
        }
      } catch (_) {
        createdAt = null;
      }
    }

    // Присутствие: last_seen_at + is_online (по возможности)
    DateTime? lastSeenAt;
    if (map['last_seen_at'] != null) {
      try {
        if (map['last_seen_at'] is String) {
          lastSeenAt = DateTime.parse(map['last_seen_at']).toLocal();
        } else if (map['last_seen_at'] is DateTime) {
          lastSeenAt = (map['last_seen_at'] as DateTime).toLocal();
        }
      } catch (_) {
        lastSeenAt = null;
      }
    }

    bool isOnline = false;
    final rawOnline = map['is_online'];
    if (rawOnline is bool) {
      isOnline = rawOnline;
    } else if (rawOnline is num) {
      isOnline = rawOnline != 0;
    } else if (rawOnline is String) {
      isOnline = rawOnline == '1' || rawOnline.toLowerCase() == 'true';
    }

    // Парсим age
    int? age;
    if (map['age'] != null) {
      if (map['age'] is int) {
        age = map['age'] as int;
      } else if (map['age'] is String) {
        age = int.tryParse(map['age']);
      } else if (map['age'] is num) {
        age = (map['age'] as num).toInt();
      }
    }

    // Парсим roles
    List<String> rolesList = [];
    if (map['roles'] != null) {
      try {
        if (map['roles'] is String) {
          final parsed = (map['roles'] as String).trim();
          if (parsed.startsWith('[') && parsed.endsWith(']')) {
            final decoded = json.decode(parsed) as List<dynamic>;
            rolesList = decoded.map((e) => e.toString()).toList();
          } else {
            rolesList = [parsed];
          }
        } else if (map['roles'] is List) {
          rolesList = (map['roles'] as List).map((e) => e.toString()).toList();
        }
      } catch (_) {
        // Если парсинг не удался, используем preferred_role
        if (map['role'] != null) {
          rolesList = [map['role'].toString()];
        }
      }
    } else if (map['role'] != null) {
      rolesList = [map['role'].toString()];
    }

    int? parseCount(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v);
      return null;
    }

    return Friend(
      id: idString,
      username:
          (map['username'] ?? map['login'] ?? map['name'] ?? '').toString(),
      status: map['status'] as String?,
      requestedById: map['requested_by_id'] != null
          ? (map['requested_by_id'] as num).toInt()
          : null,
      requestedToId: map['requested_to_id'] != null
          ? (map['requested_to_id'] as num).toInt()
          : null,
      role: map['role'] as String?,
      experience: map['experience'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      realName: map['real_name'] as String?,
      age: age,
      createdAt: createdAt,
      lastSeenAt: lastSeenAt,
      isOnline: isOnline,
      roles: rolesList,
      mutualFriendsCount: parseCount(map['mutual_friends_count']),
      charactersCount: parseCount(map['characters_count']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      if (status != null) 'status': status,
      if (requestedById != null) 'requested_by_id': requestedById,
      if (requestedToId != null) 'requested_to_id': requestedToId,
      if (role != null) 'role': role,
      if (experience != null) 'experience': experience,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (realName != null) 'real_name': realName,
      if (age != null) 'age': age,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt!.toIso8601String(),
      'is_online': isOnline,
      if (roles.isNotEmpty) 'roles': roles,
      if (mutualFriendsCount != null)
        'mutual_friends_count': mutualFriendsCount,
      if (charactersCount != null) 'characters_count': charactersCount,
    };
  }
}
