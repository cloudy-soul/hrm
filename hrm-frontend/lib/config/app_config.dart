/// Application configuration for different environments.
/// Modify these values based on your deployment environment.

class AppConfig {
  // Private constructor to prevent instantiation
  AppConfig._();

  /// Current environment - change this to switch configurations
  /// Options: 'development', 'staging', 'production'
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  /// API Base URL configuration
  static String get apiBaseUrl {
    switch (environment) {
      case 'production':
        return _productionApiUrl;
      case 'staging':
        return _stagingApiUrl;
      case 'development':
      default:
        return _developmentApiUrl;
    }
  }

  // ============================================
  // CONFIGURE YOUR URLS HERE
  // ============================================

  /// Development API URL (local testing)
  /// For Android Emulator: use 10.0.2.2 instead of localhost
  /// For iOS Simulator: use localhost or 127.0.0.1
  /// For Physical Device: use your computer's local IP address
  static const String _developmentApiUrl = 'http://192.168.1.29:8080/api';

  /// Staging API URL (test server)
  static const String _stagingApiUrl = 'http://staging.someserver.com/api';

  /// Production API URL (live server)
  static const String _productionApiUrl = 'https://api.someserver.com/api';

  // ============================================
  // HELPFUL IP ADDRESSES FOR DEVELOPMENT
  // ============================================
  // Android Emulator → Computer localhost: 10.0.2.2
  // iOS Simulator → Computer localhost: 127.0.0.1 or localhost
  // Physical Device → Computer local IP: Check with 'ifconfig' or 'ipconfig'
  // Web Browser → localhost or 127.0.0.1

  /// Whether to show debug information
  static bool get isDebugMode => environment == 'development';

  /// Request timeout duration
  static const Duration requestTimeout = Duration(seconds: 30);
}

