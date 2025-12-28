import 'dart:convert';

class FriendRequestStatus {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const declined = 'declined';
}

class Friend {
  final String id; // Составной id: "user_id_friend_id" или просто id друга
  final String username;
  final String? status; // pending, accepted, declined
  final int? requestedById; // кто отправил заявку (для входящих заявок)
  final int? requestedToId; // кому отправлена заявка (для исходящих заявок)
  final String? role;
  final String? experience;
  final String? avatarUrl;
  final String? realName;
  final int? age;
  final DateTime? createdAt;
  final List<String> roles;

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
    List<String>? roles,
  }) : roles = roles ?? const [];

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
      roles: rolesList,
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
      if (roles.isNotEmpty) 'roles': roles,
    };
  }
}
