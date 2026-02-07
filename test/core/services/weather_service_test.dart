import 'package:commute_iq/core/services/weather_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Mock class for Dio
class MockDio extends Mock implements Dio {}

void main() {
  late WeatherService weatherService;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    weatherService = WeatherService(mockDio);
  });

  group('WeatherData', () {
    test('should parse weather condition correctly from API response', () {
      final json = {
        'weather': [
          {'main': 'Rain', 'description': 'light rain'},
        ],
        'main': {
          'temp': 25.5,
          'humidity': 70,
        },
        'wind': {
          'speed': 5.2,
        },
      };

      final weatherData = WeatherData.fromJson(json);

      expect(weatherData.temperature, 25.5);
      expect(weatherData.condition, WeatherCondition.rain);
      expect(weatherData.description, 'light rain');
      expect(weatherData.humidity, 70);
      expect(weatherData.windSpeed, 5.2);
    });

    test('should identify unsuitable weather for outdoor commute', () {
      final rainWeather = WeatherData(
        temperature: 20,
        condition: WeatherCondition.rain,
        description: 'heavy rain',
        humidity: 90,
        windSpeed: 10,
        timestamp: DateTime.now(),
      );

      expect(rainWeather.isSuitableForOutdoorCommute, false);
    });

    test('should identify suitable weather for outdoor commute', () {
      final clearWeather = WeatherData(
        temperature: 25,
        condition: WeatherCondition.clear,
        description: 'clear sky',
        humidity: 50,
        windSpeed: 3,
        timestamp: DateTime.now(),
      );

      expect(clearWeather.isSuitableForOutdoorCommute, true);
    });

    test('should calculate severity score correctly', () {
      final clearWeather = WeatherData(
        temperature: 25,
        condition: WeatherCondition.clear,
        description: 'clear',
        humidity: 50,
        windSpeed: 3,
        timestamp: DateTime.now(),
      );

      final rainWeather = clearWeather.copyWith(
        condition: WeatherCondition.rain,
      );

      final thunderWeather = clearWeather.copyWith(
        condition: WeatherCondition.thunderstorm,
      );

      expect(clearWeather.severityScore, 0.0);
      expect(rainWeather.severityScore, 0.7);
      expect(thunderWeather.severityScore, 1.0);
    });
  });

  group('WeatherService', () {
    test('should apply correct penalty for bike in rain', () {
      final weather = WeatherData(
        temperature: 20,
        condition: WeatherCondition.rain,
        description: 'rain',
        humidity: 80,
        windSpeed: 10,
        timestamp: DateTime.now(),
      );

      final penalty = weatherService.applyWeatherPenalty(weather, 'bike');

      expect(penalty, 1.5); // 50% penalty
    });

    test('should apply correct penalty for bike in snow', () {
      final weather = WeatherData(
        temperature: 0,
        condition: WeatherCondition.snow,
        description: 'snow',
        humidity: 90,
        windSpeed: 15,
        timestamp: DateTime.now(),
      );

      final penalty = weatherService.applyWeatherPenalty(weather, 'bike');

      expect(penalty, 2.0); // 100% penalty
    });

    test('should apply no penalty for car in clear weather', () {
      final weather = WeatherData(
        temperature: 25,
        condition: WeatherCondition.clear,
        description: 'clear',
        humidity: 50,
        windSpeed: 5,
        timestamp: DateTime.now(),
      );

      final penalty = weatherService.applyWeatherPenalty(weather, 'car');

      expect(penalty, 1.0); // No penalty
    });

    test('should apply minor penalty for car in snow', () {
      final weather = WeatherData(
        temperature: -5,
        condition: WeatherCondition.snow,
        description: 'heavy snow',
        humidity: 95,
        windSpeed: 20,
        timestamp: DateTime.now(),
      );

      final penalty = weatherService.applyWeatherPenalty(weather, 'car');

      expect(penalty, 1.1); // 10% penalty
    });

    test('should clear cache', () {
      weatherService.clearCache();
      // No exception should be thrown
      expect(true, true);
    });
  });

  group('WeatherCondition Parsing', () {
    test('should parse Clear correctly', () {
      final json = {
        'weather': [
          {'main': 'Clear', 'description': 'clear sky'},
        ],
        'main': {'temp': 25, 'humidity': 50},
        'wind': {'speed': 3},
      };

      final weather = WeatherData.fromJson(json);
      expect(weather.condition, WeatherCondition.clear);
    });

    test('should parse Clouds correctly', () {
      final json = {
        'weather': [
          {'main': 'Clouds', 'description': 'broken clouds'},
        ],
        'main': {'temp': 20, 'humidity': 60},
        'wind': {'speed': 5},
      };

      final weather = WeatherData.fromJson(json);
      expect(weather.condition, WeatherCondition.cloudy);
    });

    test('should parse Rain correctly', () {
      final json = {
        'weather': [
          {'main': 'Rain', 'description': 'moderate rain'},
        ],
        'main': {'temp': 18, 'humidity': 85},
        'wind': {'speed': 8},
      };

      final weather = WeatherData.fromJson(json);
      expect(weather.condition, WeatherCondition.rain);
    });

    test('should parse Snow correctly', () {
      final json = {
        'weather': [
          {'main': 'Snow', 'description': 'light snow'},
        ],
        'main': {'temp': -2, 'humidity': 90},
        'wind': {'speed': 10},
      };

      final weather = WeatherData.fromJson(json);
      expect(weather.condition, WeatherCondition.snow);
    });
  });
}

extension on WeatherData {
  WeatherData copyWith({
    double? temperature,
    WeatherCondition? condition,
    String? description,
    int? humidity,
    double? windSpeed,
    DateTime? timestamp,
  }) {
    return WeatherData(
      temperature: temperature ?? this.temperature,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
