import 'dart:convert';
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

  User({
    required this.tenant,
    required this.name,
    required this.email,
    required this.type,
    required this.id,
    required this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    var rawTenant = json['tenant'];
    Map<String, dynamic>? tenantMap;
    if (rawTenant != null && rawTenant.toString() != "{}" && rawTenant.toString().isNotEmpty) {
      if (rawTenant is String) {
        try {
          tenantMap = jsonDecode(rawTenant);
        } catch (e) {
          tenantMap = null;
        }
      } else if (rawTenant is Map) {
        tenantMap = Map<String, dynamic>.from(rawTenant);
      }
    }

    var rawPermissions = json['permissions'];
    List<dynamic>? permissionsList;
    if (rawPermissions != null) {
      if (rawPermissions is String) {
        try {
          permissionsList = jsonDecode(rawPermissions);
        } catch (e) {
          permissionsList = null;
        }
      } else if (rawPermissions is List) {
        permissionsList = rawPermissions;
      }
    }

    return User(
      tenant: tenantMap == null ? null : Tenant.fromJson(tenantMap),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      id: json['sub'] ?? '',
      type: UserType.values.firstWhere(
        (e) => e.name.toUpperCase() == json['type'].toString().toUpperCase(),
        orElse: () => UserType.STUDENT,
      ),
      permissions: permissionsList?.map((p) {
        var pStr = p.toString().toUpperCase();
        return Permission.values
            .where((e) => e.name.toUpperCase() == pStr)
            .firstOrNull;
      }).whereType<Permission>().toList() ?? [],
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
    };
  }
}
