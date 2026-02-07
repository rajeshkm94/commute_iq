import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../constants/api_endpoints.dart';
import '../errors/exceptions.dart';

/// Google Maps service for route distance calculation
class GoogleMapsService {
  GoogleMapsService(this._dio);

  final Dio _dio;

  /// Calculate distance between two points using Distance Matrix API
  Future<double?> calculateDistance({
    required LatLng origin,
    required LatLng destination,
  }) async {
    final apiKey = ApiEndpoints.googleMapsApiKey;
    if (apiKey.isEmpty) {
      throw const ServerException(
        message: 'Google Maps API key not configured',
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.distanceMatrixEndpoint,
        queryParameters: {
          'origins': '${origin.latitude},${origin.longitude}',
          'destinations': '${destination.latitude},${destination.longitude}',
          'key': apiKey,
          'mode': 'driving',
          'units': 'metric',
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;

        if (data['status'] == 'OK') {
          final rows = data['rows'] as List;
          if (rows.isNotEmpty) {
            final elements = rows[0]['elements'] as List;
            if (elements.isNotEmpty) {
              final element = elements[0] as Map<String, dynamic>;

              if (element['status'] == 'OK') {
                final distance = element['distance'] as Map<String, dynamic>;
                final meters = distance['value'] as int;
                return meters / 1000.0; // Convert to km
              }
            }
          }
        }
      }

      return null;
    } on DioException catch (e) {
      throw ServerException(
        message: 'Google Maps API error: ${e.message}',
      );
    } catch (e) {
      throw ServerException(
        message: 'Unexpected error calculating distance: $e',
      );
    }
  }

  /// Get place predictions for autocomplete
  Future<List<PlacePrediction>> getPlacePredictions(String input) async {
    if (input.isEmpty) return [];

    final apiKey = ApiEndpoints.googleMapsApiKey;
    if (apiKey.isEmpty) {
      throw const ServerException(
        message: 'Google Maps API key not configured',
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.placesEndpoint,
        queryParameters: {
          'input': input,
          'key': apiKey,
          'types': 'geocode',
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;

        if (data['status'] == 'OK') {
          final predictions = data['predictions'] as List;
          return predictions
              .map((p) => PlacePrediction.fromJson(p as Map<String, dynamic>))
              .toList();
        }
      }

      return [];
    } on DioException catch (e) {
      throw ServerException(
        message: 'Google Maps API error: ${e.message}',
      );
    }
  }

  /// Get coordinates from place ID
  Future<LatLng?> getCoordinatesFromPlaceId(String placeId) async {
    final apiKey = ApiEndpoints.googleMapsApiKey;
    if (apiKey.isEmpty) {
      throw const ServerException(
        message: 'Google Maps API key not configured',
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.geocodeEndpoint,
        queryParameters: {
          'place_id': placeId,
          'key': apiKey,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;

        if (data['status'] == 'OK') {
          final results = data['results'] as List;
          if (results.isNotEmpty) {
            final location =
                results[0]['geometry']['location'] as Map<String, dynamic>;
            return LatLng(
              (location['lat'] as num).toDouble(),
              (location['lng'] as num).toDouble(),
            );
          }
        }
      }

      return null;
    } on DioException catch (e) {
      throw ServerException(
        message: 'Google Maps API error: ${e.message}',
      );
    }
  }
}

/// Place prediction model
class PlacePrediction {
  const PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    final structuredFormatting =
        json['structured_formatting'] as Map<String, dynamic>?;

    return PlacePrediction(
      placeId: json['place_id'] as String,
      description: json['description'] as String,
      mainText: structuredFormatting?['main_text'] as String? ?? '',
      secondaryText: structuredFormatting?['secondary_text'] as String? ?? '',
    );
  }

  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;
}
