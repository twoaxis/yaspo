class AuthResponse {
  AuthResponse({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] ?? json['accessToken'] ?? "",
      refreshToken: json['refresh_token'] ?? json['refreshToken'] ?? "",
    );
  }

  factory AuthResponse.empty() {
    return AuthResponse(accessToken: "", refreshToken: "");
  }
}
