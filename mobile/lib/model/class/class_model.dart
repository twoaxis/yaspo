class ClassModel {
  final String id;
  final String name;
  final bool isPending;

  ClassModel({required this.id, required this.name, this.isPending = false});

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isPending: json['isPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'isPending': isPending};
  }
}
