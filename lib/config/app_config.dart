import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  // Private constructor to prevent instantiation
  AppConfig._();

  /// Returns the API base URL from the .env file.
  /// If not found, it falls back to a default localhost URL.
  /// The returned URL is guaranteed to NOT have a trailing slash.
  static String get apiBaseUrl {
    final envUrl = dotenv.env['API_BASE_URL']?.trim();
    if (envUrl != null && envUrl.isNotEmpty) {
      // Remove trailing slashes
      return envUrl.replaceFirst(RegExp(r'/+$'), '');
    }
    throw Exception('API_BASE_URL not found in .env');
  }
}
