/// Runtime API configuration passed via `--dart-define`.
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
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
