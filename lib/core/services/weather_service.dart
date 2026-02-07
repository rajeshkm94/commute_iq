import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../errors/exceptions.dart';

/// Weather condition types
enum WeatherCondition {
  clear,
  cloudy,
  rain,
  snow,
  thunderstorm,
  fog,
  unknown,
}

/// Weather data model
class WeatherData {
  const WeatherData({
    required this.temperature,
    required this.condition,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.timestamp,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final weather = json['weather'][0] as Map<String, dynamic>;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;

    return WeatherData(
      temperature: (main['temp'] as num).toDouble(),
      condition: _parseCondition(weather['main'] as String),
      description: weather['description'] as String,
      humidity: (main['humidity'] as num).toInt(),
      windSpeed: (wind['speed'] as num).toDouble(),
      timestamp: DateTime.now(),
    );
  }

  final double temperature;
  final WeatherCondition condition;
  final String description;
  final int humidity;
  final double windSpeed;
  final DateTime timestamp;

  /// Check if weather is suitable for outdoor commute (bike/walk)
  bool get isSuitableForOutdoorCommute {
    return condition != WeatherCondition.rain &&
        condition != WeatherCondition.snow &&
        condition != WeatherCondition.thunderstorm;
  }

  /// Get weather severity score (0-1, where 1 is worst)
  double get severityScore {
    switch (condition) {
      case WeatherCondition.clear:
      case WeatherCondition.cloudy:
        return 0;
      case WeatherCondition.fog:
        return 0.3;
      case WeatherCondition.rain:
        return 0.7;
      case WeatherCondition.snow:
        return 0.8;
      case WeatherCondition.thunderstorm:
        return 1;
      case WeatherCondition.unknown:
        return 0.5;
    }
  }

  static WeatherCondition _parseCondition(String condition) {
    final lower = condition.toLowerCase();
    if (lower.contains('clear')) return WeatherCondition.clear;
    if (lower.contains('cloud')) return WeatherCondition.cloudy;
    if (lower.contains('rain') || lower.contains('drizzle')) {
      return WeatherCondition.rain;
    }
    if (lower.contains('snow')) return WeatherCondition.snow;
    if (lower.contains('thunder')) return WeatherCondition.thunderstorm;
    if (lower.contains('fog') || lower.contains('mist')) {
      return WeatherCondition.fog;
    }
    return WeatherCondition.unknown;
  }
}

/// Weather service for fetching current weather conditions
class WeatherService {
  WeatherService(this._dio);

  final Dio _dio;
  WeatherData? _cachedWeather;
  DateTime? _cacheTime;
  static const _cacheDuration = Duration(minutes: 30);

  /// Get current weather by location coordinates
  Future<WeatherData> getCurrentWeather({
    required double latitude,
    required double longitude,
    bool forceRefresh = false,
  }) async {
    // Check cache
    if (!forceRefresh &&
        _cachedWeather != null &&
        _cacheTime != null &&
        DateTime.now().difference(_cacheTime!) < _cacheDuration) {
      return _cachedWeather!;
    }

    final apiKey = ApiEndpoints.weatherApiKey;
    if (apiKey.isEmpty) {
      throw const ServerException(message: 'Weather API key not configured');
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.currentWeatherEndpoint,
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': apiKey,
          'units': 'metric', // Celsius
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        _cachedWeather = WeatherData.fromJson(response.data!);
        _cacheTime = DateTime.now();
        return _cachedWeather!;
      } else {
        throw const ServerException(message: 'Failed to fetch weather data');
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'Weather API error: ${e.message}',
      );
    } catch (e) {
      throw ServerException(
        message: 'Unexpected error fetching weather: $e',
      );
    }
  }

  /// Get current weather by city name
  Future<WeatherData> getCurrentWeatherByCity(String cityName) async {
    final apiKey = ApiEndpoints.weatherApiKey;
    if (apiKey.isEmpty) {
      throw const ServerException(message: 'Weather API key not configured');
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.currentWeatherEndpoint,
        queryParameters: {
          'q': cityName,
          'appid': apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return WeatherData.fromJson(response.data!);
      } else {
        throw const ServerException(message: 'Failed to fetch weather data');
      }
    } on DioException catch (e) {
      throw ServerException(
        message: 'Weather API error: ${e.message}',
      );
    }
  }

  /// Clear cache
  void clearCache() {
    _cachedWeather = null;
    _cacheTime = null;
  }

  /// Apply weather-based penalty to transport mode score
  /// Returns a multiplier (1.0 = no penalty, >1.0 = cost increase)
  double applyWeatherPenalty(
    WeatherData weather,
    String transportMode,
  ) {
    final mode = transportMode.toLowerCase();

    // Outdoor modes are heavily affected by bad weather
    if (mode.contains('bike') ||
        mode.contains('cycle') ||
        mode.contains('walk') ||
        mode.contains('motorcycle')) {
      if (weather.condition == WeatherCondition.rain) {
        return 1.5; // 50% penalty
      }
      if (weather.condition == WeatherCondition.snow) {
        return 2; // 100% penalty (double cost perception)
      }
      if (weather.condition == WeatherCondition.thunderstorm) {
        return 3; // 200% penalty (dangerous)
      }
    }

    // Cars slightly affected by snow
    if (mode.contains('car') && weather.condition == WeatherCondition.snow) {
      return 1.1; // 10% penalty
    }

    return 1; // No penalty
  }
}
