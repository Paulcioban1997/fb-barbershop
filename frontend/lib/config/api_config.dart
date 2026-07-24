import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    const deployedApiBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (deployedApiBaseUrl.isNotEmpty) {
      return deployedApiBaseUrl;
    }

    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    return 'http://127.0.0.1:8000';
  }
}
