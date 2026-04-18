import 'package:yaspo_mobile/enums/permission.dart';

class Staff {
  final String id;
  final String name;
  final String email;
  final List<Permission> permissions;
  final String createdAt;
  final List<String> assignedClassIds;

  Staff({
    required this.id,
    required this.name,
    required this.email,
    required this.permissions,
    required this.createdAt,
    this.assignedClassIds = const [],
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      permissions: (json['permissions'] as List<dynamic>)
          .map((p) => Permission.values.firstWhere((e) => e.name == p))
          .toList(),
      createdAt: json['created_at'],
      assignedClassIds: (json['assigned_classes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  factory Staff.empty() {
    return Staff(
      id: "",
      name: "",
      email: "",
      permissions: [],
      createdAt: "",
      assignedClassIds: [],
    );
  }
}
