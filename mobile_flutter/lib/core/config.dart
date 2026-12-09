class AppConfig {
  // Point to your FastAPI Secure API Gateway.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://vibemap-12bm.onrender.com',
  );
}