/// Application-wide configuration for ITD HRMS
/// Designed for local execution (Localhost:8080 Serverpod backend)
class AppConfig {
  /// Base URL of the Serverpod backend server.
  /// Defaults to localhost for development; override in production with:
  /// --dart-define=SERVER_URL=https://hrms-server-e4ba.onrender.com/
  static const String serverUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: 'http://localhost:8080/',
  );

  /// Application details
  static const String appName = 'ITD HRMS';
  static const String version = '2.5.0';

  /// Flags indicating local development mode
  static const bool isLocal = true;
}
