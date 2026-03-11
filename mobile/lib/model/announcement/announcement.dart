class Announcement {
  final String id;
  final String content;
  final String authorName;
  final String createdAt;

  Announcement({
    required this.id,
    required this.content,
    required this.authorName,
    required this.createdAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] ?? '',
      content: json['content'] ?? '',
      authorName: json['author'] ?? 'Unknown Author',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'author': authorName,
      'created_at': createdAt,
    };
  }
}
