import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/enums/user_type.dart';
import 'package:yaspo_staff/model/tenant/tenant.dart';

class User {
  final Tenant? tenant;
  final String name;
  final String email;
  final UserType type;
  final String id;
  final List<Permission> permissions;

  User({
    required this.tenant,
    required this.name,
    required this.email,
    required this.type,
    required this.id,
    required this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      tenant: json['tenant'] != null && json['tenant'] is Map<String, dynamic>
          ? Tenant.fromJson(json['tenant'])
          : null,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      id: json['sub'] ?? '',
      type: UserType.values.firstWhere(
        (e) => e.name.toUpperCase() == json['type'].toString().toUpperCase(),
      ),
      permissions: Permission.values.where(
        (e) =>
            e.name.toUpperCase() ==
            json['permissions'].toString().toUpperCase(),
      ).toList(),
    );
  }
}
