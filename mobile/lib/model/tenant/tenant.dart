import 'package:yaspo_mobile/enums/tenant_type.dart';

class Tenant {
  final String id;
  final String name;
  final TenantType type;
  final String? plan;

  Tenant({
    required this.id,
    required this.name,
    required this.type,
    this.plan,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      plan: json['plan']?.toString(),
      type: TenantType.values.firstWhere(
        (e) => e.name.toUpperCase() == json['type'].toString().toUpperCase(),
        orElse: () => TenantType.ORGANIZATION,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'type': type.name, 'plan': plan};
  }
}
