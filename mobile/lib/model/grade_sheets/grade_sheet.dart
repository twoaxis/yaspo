class GradeSheet {
  final String id;
  final String name;
  final bool? visible;
  final String? grade;
  final bool isPending;

  GradeSheet({
    required this.id,
    required this.name,
    this.visible,
    this.grade,
    this.isPending = false,
  });

  factory GradeSheet.fromJson(Map<String, dynamic> json) {
    return GradeSheet(
      id: json['id'],
      name: json['name'],
      visible: json['visible'],
      grade: json['grade'],
      isPending: json['isPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'visible': visible,
      'grade': grade,
      'isPending': isPending,
    };
  }
}
