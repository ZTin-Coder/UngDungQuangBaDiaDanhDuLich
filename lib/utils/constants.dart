export 'app_colors.dart';
export 'app_constants.dart';

class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const bool useLocalDemoData = bool.fromEnvironment(
    'USE_LOCAL_DEMO_DATA',
    defaultValue: apiBaseUrl == '',
  );
}

class AppEndpoints {
  AppEndpoints._();

  static const String landmarks = '/api/landmarks';
}
