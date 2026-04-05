class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static Uri apiUri(String path) {
    if (apiBaseUrl.isEmpty) {
      throw StateError('API_BASE_URL is not configured.');
    }

    return Uri.parse('$apiBaseUrl$path');
  }
}
