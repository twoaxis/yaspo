class QuizResult {
  final int score;
  final int totalPoints;

  QuizResult({
    required this.score,
    required this.totalPoints,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      score: json['score'] ?? 0,
      totalPoints: json['total_points'] ?? 0,
    );
  }
}
