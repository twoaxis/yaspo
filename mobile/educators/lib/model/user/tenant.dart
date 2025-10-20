import 'package:yaspo_educators/enums/tenant_type.dart';

class TenantModel {
  final String id;
  final String name;
  final TenantType type;

  TenantModel({required this.id, required this.name, required this.type});

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    return TenantModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: TenantType.values.firstWhere(
        (e) => e.name.toUpperCase() == json['type'].toString().toUpperCase(),
        orElse: () => TenantType.ORGANIZATION,
      ),
    );
  }
}
