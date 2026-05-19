class Meeting {
  final int id;
  final String name;
  final String time;
  final String status;

  const Meeting({
    required this.id,
    required this.name,
    required this.time,
    required this.status,
  });

  bool get isActive => status == 'ACTIVE';

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'] as int,
      name: json['name'] as String,
      time: json['time'] as String,
      status: json['status'] as String,
    );
  }

  Meeting copyWith({String? status}) {
    return Meeting(
      id: id,
      name: name,
      time: time,
      status: status ?? this.status,
    );
  }
}
