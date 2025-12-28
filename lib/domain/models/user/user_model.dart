import 'dart:convert';

class UserRole {
  static const master = 'Мастер';
  static const player = 'Игрок';
}

class User {
  final int id;
  final String username;
  final String role;
  final List<String> roles;
  final String? avatarUrl;
  final String? experience;
  final String? realName;
  final int? age;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.username,
    required this.role,
    List<String>? roles,
    this.avatarUrl,
    this.experience,
    this.realName,
    this.age,
    this.createdAt,
  }) : roles = roles ?? const [];

  bool get isMaster => roles.contains(UserRole.master) || role == UserRole.master;
  bool get isPlayer => roles.contains(UserRole.player) || role == UserRole.player;
  bool get hasMultipleRoles => roles.length > 1;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'roles': roles,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (experience != null) 'experience': experience,
      if (realName != null) 'real_name': realName,
      if (age != null) 'age': age,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    final preferredRole = (map['role'] ?? map['preferred_role'] ?? UserRole.player).toString();
    
    List<String> rolesList = [];
    if (map['roles'] != null) {
      if (map['roles'] is String) {
        try {
          final parsed = (map['roles'] as String).trim();
          if (parsed.startsWith('[') && parsed.endsWith(']')) {
            final decoded = json.decode(parsed) as List<dynamic>;
            rolesList = decoded.map((e) => e.toString()).toList();
          } else {
            rolesList = [parsed];
          }
        } catch (_) {
          rolesList = [preferredRole];
        }
      } else if (map['roles'] is List) {
        rolesList = (map['roles'] as List).map((e) => e.toString()).toList();
      }
    }
    
    if (rolesList.isEmpty) {
      rolesList = [preferredRole];
    }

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

    return User(
      id: (map['id'] as num).toInt(),
      username: (map['username'] ?? map['login'] ?? '').toString(),
      role: preferredRole,
      roles: rolesList,
      avatarUrl: map['avatar_url'] as String?,
      experience: map['experience'] as String?,
      realName: map['real_name'] as String?,
      age: age,
      createdAt: createdAt,
    );
  }
  
  User copyWith({
    int? id,
    String? username,
    String? role,
    List<String>? roles,
    String? avatarUrl,
    String? experience,
    String? realName,
    int? age,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      role: role ?? this.role,
      roles: roles ?? this.roles,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      experience: experience ?? this.experience,
      realName: realName ?? this.realName,
      age: age ?? this.age,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
