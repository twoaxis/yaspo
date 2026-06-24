class Assignment {
  final String id;
  final String title;
  final String description;
  final String author;
  final int maxGrade;
  final String dueDate;
  final bool submitted;
  final bool isVisible;

  Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.author,
    required this.maxGrade,
    required this.dueDate,
    this.submitted = false,
    this.isVisible = false,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      author: json['author'] ?? '',
      maxGrade: json['max_grade'] ?? 0,
      dueDate: json['due_date'] ?? '',
      submitted: json['submitted'] ?? false,
      isVisible: json['visible'] ?? false,
    );
  }
}
