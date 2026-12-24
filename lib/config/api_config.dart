/// Runtime API configuration passed via `--dart-define`.
class ApiConfig {
  const ApiConfig._();

  /// Deployed dev backend on Cloud Run. Override with
  /// `--dart-define=API_BASE_URL=http://localhost:8080` for a local backend.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        'https://brightsmile-backend-dev-674105999007.asia-south1.run.app',
  );

  static const String clinicSlug = String.fromEnvironment(
    'CLINIC_SLUG',
    defaultValue: 'faciomax',
  );

  static const bool useDemoData = bool.fromEnvironment(
    'USE_DEMO_DATA',
    defaultValue: false,
  );
}
