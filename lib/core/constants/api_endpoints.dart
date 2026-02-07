import 'package:flutter_dotenv/flutter_dotenv.dart';

/// API endpoints configuration
class ApiEndpoints {
  ApiEndpoints._();

  // ============ Base URLs ============

  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://api.commuteiq.app';
  static String get googleMapsBaseUrl => 'https://maps.googleapis.com/maps/api';
  static String get weatherBaseUrl => 'https://api.openweathermap.org/data/2.5';

  // ============ API Keys ============

  static String get googleMapsApiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
  static String get weatherApiKey => dotenv.env['WEATHER_API_KEY'] ?? '';
  static String get aiApiKey => dotenv.env['AI_API_KEY'] ?? '';
  static String get aiApiUrl =>
      dotenv.env['AI_API_URL'] ?? 'https://api.openai.com/v1';

  // ============ Google Maps API ============

  static String get directionsEndpoint => '$googleMapsBaseUrl/directions/json';
  static String get geocodeEndpoint => '$googleMapsBaseUrl/geocode/json';
  static String get placesEndpoint =>
      '$googleMapsBaseUrl/place/autocomplete/json';
  static String get distanceMatrixEndpoint =>
      '$googleMapsBaseUrl/distancematrix/json';

  // ============ Weather API ============

  static String get currentWeatherEndpoint => '$weatherBaseUrl/weather';
  static String get forecastEndpoint => '$weatherBaseUrl/forecast';

  // ============ AI API ============

  static String get aiChatEndpoint => '$aiApiUrl/chat/completions';

  // ============ App Backend (if applicable) ============

  static String get userEndpoint => '$baseUrl/api/v1/users';
  static String get syncEndpoint => '$baseUrl/api/v1/sync';
  static String get analyticsEndpoint => '$baseUrl/api/v1/analytics';

  // ============ Timeouts ============

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
