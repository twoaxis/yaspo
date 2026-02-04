class Student {
  final String id;
  final String name;
  final String email;
  final String createdAt;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      name: json['name'],
      email: json['email'] ,
      createdAt: json['created_at'] ,
    );
  }

  factory Student.empty() {
    return Student(id: "", name: "", email: "", createdAt: "");
  }
}
