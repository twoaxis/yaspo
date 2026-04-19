import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/model/tenant/tenant.dart';

class User {
  final Tenant? tenant;
  final String name;
  final String email;
  final UserType type;
  final String id;
  final List<Permission> permissions;
  final List<String> assignedClassIds;

  User({
    required this.tenant,
    required this.name,
    required this.email,
    required this.type,
    required this.id,
    required this.permissions,
    this.assignedClassIds = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      tenant: (json['tenant'] == null || json['tenant'].toString() == "{}")
          ? null
          : Tenant.fromJson(json['tenant']),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      id: json['sub'] ?? '',
      type: UserType.values.firstWhere(
        (e) => e.name.toUpperCase() == json['type'].toString().toUpperCase(),
        orElse: () => UserType.STUDENT,
      ),
      permissions:
          (json['permissions'] as List<dynamic>?)?.map((p) {
            var pStr = p.toString().toUpperCase();
            return Permission.values.where((e) => e.name.toUpperCase() == pStr).firstOrNull;
          }).whereType<Permission>().toList() ??
          [],
      assignedClassIds: (json['assigned_classes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tenant': tenant?.toJson(),
      'name': name,
      'email': email,
      'sub': id,
      'type': type.name,
      'permissions': permissions.map((p) => p.name).toList(),
      'assigned_classes': assignedClassIds,
    };
  }
}
