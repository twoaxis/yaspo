class Announcements {
  final String id;
  final String content;
  final String authorName;
  final String createdAt;

  Announcements({
    required this.id,
    required this.content,
    required this.authorName,
    required this.createdAt,
  });

  factory Announcements.fromJson(Map<String, dynamic> json) {
    return Announcements(
      id: json['id'] ?? '',
      content: json['content'] ?? '',
      authorName: json['author'] ?? 'Unknown Author',
      createdAt: json['created_at'] ?? '',
    );
  }
}
