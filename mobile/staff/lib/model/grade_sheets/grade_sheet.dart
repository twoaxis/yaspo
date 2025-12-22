class GradeSheet {
  final String id;
  final String name;
  final bool visible;

  GradeSheet({
    required this.id,
    required this.name,
    required this.visible,

  });

  factory GradeSheet.fromJson(Map<String, dynamic> json) {
    return GradeSheet(
      id: json['id'],
      name: json['name'] ,
      visible: json['visible']
    );
  }
}
