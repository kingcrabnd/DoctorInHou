import 'package:flutter/foundation.dart';

/// Authenticated user profile model mapped from `/api/v1/auth/me` (Keycloak JWT).
@immutable
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.doctorId,
    this.avatarUrl,
    this.roles = const <String>[],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final roles = rawRoles is List<dynamic>
        ? rawRoles.map((item) => item.toString()).toList()
        : const <String>[];

    return UserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      doctorId: (json['doctor_id'] ?? json['doctorId'])?.toString(),
      avatarUrl: (json['avatarUrl'] ?? json['avatar_url']) as String?,
      roles: roles,
    );
  }

  final String id;
  final String name;
  final String email;
  final String? doctorId;
  final String? avatarUrl;
  final List<String> roles;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        if (doctorId != null) 'doctor_id': doctorId,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (roles.isNotEmpty) 'roles': roles,
      };

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? doctorId,
    String? avatarUrl,
    List<String>? roles,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      doctorId: doctorId ?? this.doctorId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      roles: roles ?? this.roles,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserModel &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            name == other.name &&
            email == other.email &&
            doctorId == other.doctorId &&
            avatarUrl == other.avatarUrl &&
            listEquals(roles, other.roles);
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        email,
        doctorId,
        avatarUrl,
        Object.hashAll(roles),
      );
}
