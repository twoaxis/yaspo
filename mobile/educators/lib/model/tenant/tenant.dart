import 'package:yaspo_educators/enums/tenant_type.dart';

class Tenant {
  final String id;
  final String name;
  final TenantType type;

  Tenant({required this.id, required this.name, required this.type});

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: TenantType.values.firstWhere(
        (e) => e.name.toUpperCase() == json['type'].toString().toUpperCase(),
        orElse: () => TenantType.ORGANIZATION,
      ),
    );
  }
}
