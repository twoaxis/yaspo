class GradeSheet {
  final String id;
  final String name;
  final bool? visible;
  final String? grade;

  GradeSheet({required this.id, required this.name, this.visible, this.grade});

  factory GradeSheet.fromJson(Map<String, dynamic> json) {
    return GradeSheet(
      id: json['id'],
      name: json['name'],
      visible: json['visible'],
      grade: json['grade'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'visible': visible,
      'grade': grade,
    };
  }
}
