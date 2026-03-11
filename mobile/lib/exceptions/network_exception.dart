class OfflineException implements Exception {
  final String message;
  OfflineException([this.message = 'No internet connection. Please check your network and try again.']);

  @override
  String toString() => message;
}
