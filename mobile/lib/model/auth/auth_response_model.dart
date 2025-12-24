class AuthResponse {
  AuthResponse({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
    );
  }
  factory AuthResponse.empty() {
    return AuthResponse(
      accessToken: "",
      refreshToken: "",
    );
  }
}
