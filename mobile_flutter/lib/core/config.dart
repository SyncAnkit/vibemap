class AppConfig {
  // Point to your FastAPI Secure API Gateway.
  // Android Emulator -> http://10.0.2.2:8000 | Physical device -> your LAN IP or Render URL.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
}
