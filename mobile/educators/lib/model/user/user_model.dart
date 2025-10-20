import 'package:yaspo_educators/enums/permission.dart';
import 'package:yaspo_educators/enums/user_type.dart';
import 'package:yaspo_educators/model/user/tenant.dart';

class UserModel {
  final TenantModel? tenant;
  final String name;
  final String email;
  final UserType type;
  final String id;
  final Permission permission;

  UserModel({
    required this.tenant,
    required this.name,
    required this.email,
    required this.type,
    required this.id,
    required this.permission,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      tenant: json['tenant'] != null && json['tenant'] is Map<String, dynamic>
          ? TenantModel.fromJson(json['tenant'])
          : null,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      id: json['sub'] ?? '',
      type: UserType.values.firstWhere(
        (e) => e.name.toUpperCase() == json['type'].toString().toUpperCase(),
        orElse: () => UserType.STAFF,
      ),
      permission: Permission.values.firstWhere(
        (e) =>
            e.name.toUpperCase() ==
            json['permissions'].toString().toUpperCase(),
        orElse: () => Permission.MANAGE_STAFF,
      ),
    );
  }
}
