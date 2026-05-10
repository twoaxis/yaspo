import 'package:yaspo_mobile/enums/permission.dart';

class Staff {
  final String id;
  final String name;
  final String email;
  final List<Permission> permissions;
  final String createdAt;
  final bool isPending;

  Staff({
    required this.id,
    required this.name,
    required this.email,
    required this.permissions,
    required this.createdAt,
    this.isPending = false,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      permissions: (json['permissions'] as List<dynamic>)
          .map((p) => Permission.values.firstWhere((e) => e.name == p))
          .toList(),
      createdAt: json['created_at'] ?? '',
      isPending: json['isPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'permissions': permissions.map((p) => p.name).toList(),
      'created_at': createdAt,
      'isPending': isPending,
    };
  }


  factory Staff.empty() {
    return Staff(id: "", name: "", email: "", permissions: [], createdAt: "");
  }
}
