class OfflineSyncRequest {
  final String tempId;
  final String method;
  final String url;
  final Map<String, dynamic> data;
  final String entityType;
  final String classId;

  OfflineSyncRequest({
    required this.tempId,
    required this.method,
    required this.url,
    required this.data,
    required this.entityType,
    required this.classId,
  });

  factory OfflineSyncRequest.fromJson(Map<String, dynamic> json) {
    return OfflineSyncRequest(
      tempId: json['tempId'] ?? '',
      method: json['method'] ?? '',
      url: json['url'] ?? '',
      data: json['data'] != null ? Map<String, dynamic>.from(json['data']) : {},
      entityType: json['entityType'] ?? '',
      classId: json['classId'] ?? 'single',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tempId': tempId,
      'method': method,
      'url': url,
      'data': data,
      'entityType': entityType,
      'classId': classId,
    };
  }
}
