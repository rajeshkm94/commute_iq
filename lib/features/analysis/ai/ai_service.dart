import 'dart:convert';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/local_storage.dart';
import '../../commute_input/domain/entities/commute_route.dart';
import '../../commute_input/domain/entities/vehicle.dart';
import '../logic/cost_calculator.dart';

/// AI recommendation response
class AiRecommendation {
  const AiRecommendation({
    required this.rank,
    required this.mode,
    required this.costMonthly,
    this.timeDailyMin,
    required this.reason,
  });

  factory AiRecommendation.fromJson(Map<String, dynamic> json) {
    return AiRecommendation(
      rank: json['rank'] as int,
      mode: json['mode'] as String,
      costMonthly: (json['cost_monthly'] as num).toDouble(),
      timeDailyMin: json['time_daily_min'] as int?,
      reason: json['reason'] as String,
    );
  }
  final int rank;
  final String mode;
  final double costMonthly;
  final int? timeDailyMin;
  final String reason;
}

/// Complete AI response
class AiAnalysisResult {
  const AiAnalysisResult({
    required this.rankedOptions,
    required this.confidenceScore,
    required this.recommendation,
    this.warning,
  });

  factory AiAnalysisResult.fromJson(Map<String, dynamic> json) {
    return AiAnalysisResult(
      rankedOptions: (json['ranked_options'] as List)
          .map((e) => AiRecommendation.fromJson(e as Map<String, dynamic>))
          .toList(),
      confidenceScore: (json['confidence_score'] as num).toDouble(),
      recommendation: json['recommendation'] as String,
      warning: json['warning'] as String?,
    );
  }
  final List<AiRecommendation> rankedOptions;
  final double confidenceScore;
  final String recommendation;
  final String? warning;
}

/// AI Service for getting commute recommendations
class AiService {
  AiService(this._apiClient, this._localStorage);
  final ApiClient _apiClient;
  final LocalStorage _localStorage;

  /// System prompt for the AI
  static const String _systemPrompt = '''
Role: Commute Optimizer
Task: Analyze user commute data and recommend the best transport mode.
Strict Rules:
1. prioritization: LOWEST COST is #1 priority unless Time Difference > 60 mins.
2. Tone: Professional, encouraging, financial-advisor style.
3. Output: JSON only. No markdown.
4. Validation: If custom mode "Helicopter" is added, flag as "High Carbon".
5. Always provide reasoning based on actual cost calculations.
6. Do not hallucinate numbers - use only the provided data.
7. Reply in the user's language if specified.

Output format:
{
  "ranked_options": [
    {
      "rank": 1,
      "mode": "string",
      "cost_monthly": number,
      "time_daily_min": number,
      "reason": "string"
    }
  ],
  "confidence_score": number between 0 and 1,
  "recommendation": "string",
  "warning": "string or null"
}
''';

  /// Check if user can make AI requests (rate limiting)
  bool canMakeRequest() {
    return _localStorage.canUseAi();
  }

  /// Convenience method for getting a simple text recommendation
  /// Used by results page for a quick summary
  Future<String> getRecommendation({
    required CommuteRoute route,
    required List<Vehicle> vehicles,
    required List<dynamic> results,
  }) async {
    try {
      // Build simple calculations from results
      final calculations = <CostCalculationResult>[];
      for (final result in results) {
        if (result is CostCalculationResult) {
          calculations.add(result);
        }
      }

      if (calculations.isEmpty) {
        // Generate local recommendation
        return 'Add vehicles and calculate costs to get AI recommendations.';
      }

      // Try API call
      try {
        final aiResult = await getRecommendations(
          routes: [route],
          calculations: calculations,
        );
        return aiResult.recommendation;
      } catch (_) {
        // Fallback to local recommendation
        final localResult =
            generateLocalRecommendation(calculations: calculations);
        return localResult.recommendation;
      }
    } catch (e) {
      return 'Unable to generate recommendation: $e';
    }
  }

  /// Get remaining AI requests for today (free users)
  int getRemainingRequests() {
    if (_localStorage.isProUser()) return -1; // Unlimited
    return 3 - _localStorage.getAiUsageToday();
  }

  /// Build the input schema for AI
  Map<String, dynamic> _buildInputSchema({
    required List<CommuteRoute> routes,
    required List<CostCalculationResult> calculations,
    required String userPreference,
    String? language,
  }) {
    return {
      'routes': routes
          .map(
            (r) => {
              'id': r.id,
              'name': r.name,
              'dist': r.distanceKm,
              'traffic': r.trafficLevel ?? 'unknown',
            },
          )
          .toList(),
      'modes': calculations
          .map(
            (c) => {
              'id': c.vehicleId,
              'name': c.vehicleName,
              'mode': c.mode.name,
              'cost_per_km': c.costPerKm,
              'daily_cost': c.dailyCost,
              'monthly_cost': c.monthlyCost,
              'yearly_cost': c.yearlyCost,
            },
          )
          .toList(),
      'user_pref': userPreference,
      'language': language ?? 'en',
    };
  }

  /// Get AI recommendations
  Future<AiAnalysisResult> getRecommendations({
    required List<CommuteRoute> routes,
    required List<CostCalculationResult> calculations,
    String userPreference = 'lowest_cost',
    String? language,
  }) async {
    // Check rate limit
    if (!canMakeRequest()) {
      throw const RateLimitException(
        message: 'Daily AI limit reached. Upgrade to Pro for unlimited access.',
      );
    }

    try {
      // Build request payload
      final inputData = _buildInputSchema(
        routes: routes,
        calculations: calculations,
        userPreference: userPreference,
        language: language,
      );

      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.aiChatEndpoint,
        data: {
          'model': 'gpt-4o-mini',
          'messages': [
            {'role': 'system', 'content': _systemPrompt},
            {'role': 'user', 'content': jsonEncode(inputData)},
          ],
          'temperature': 0.3,
          'response_format': {'type': 'json_object'},
        },
      );

      // Parse response
      final content = response['choices'][0]['message']['content'] as String;
      final jsonResponse = jsonDecode(content) as Map<String, dynamic>;

      // Increment usage counter
      await _localStorage.incrementAiUsage();

      return AiAnalysisResult.fromJson(jsonResponse);
    } on RateLimitException {
      rethrow;
    } catch (e) {
      throw AiException(message: 'Failed to get AI recommendations: $e');
    }
  }

  /// Generate a local recommendation without API call
  /// Used as fallback when offline or API unavailable
  AiAnalysisResult generateLocalRecommendation({
    required List<CostCalculationResult> calculations,
  }) {
    if (calculations.isEmpty) {
      throw const ValidationException(message: 'No calculations provided');
    }

    // Sort by monthly cost
    final sorted = List<CostCalculationResult>.from(calculations)
      ..sort((a, b) => a.monthlyCost.compareTo(b.monthlyCost));

    final cheapest = sorted.first;
    final ranked = <AiRecommendation>[];

    for (var i = 0; i < sorted.length && i < 3; i++) {
      final calc = sorted[i];
      String reason;

      if (i == 0) {
        if (sorted.length > 1) {
          final savings = sorted.last.monthlyCost - calc.monthlyCost;
          reason =
              'Cheapest option. Saves ₹${savings.toStringAsFixed(0)} vs ${sorted.last.vehicleName}.';
        } else {
          reason = 'Your current commute option.';
        }
      } else {
        final extraCost = calc.monthlyCost - cheapest.monthlyCost;
        reason =
            'Costs ₹${extraCost.toStringAsFixed(0)} more than ${cheapest.vehicleName}.';
      }

      ranked.add(
        AiRecommendation(
          rank: i + 1,
          mode: calc.vehicleName,
          costMonthly: calc.monthlyCost,
          reason: reason,
        ),
      );
    }

    // Generate recommendation
    String recommendation;
    if (sorted.length > 1) {
      final savings = sorted.last.monthlyCost - cheapest.monthlyCost;
      if (savings > 1000) {
        recommendation =
            'Switch to ${cheapest.vehicleName} to save ₹${savings.toStringAsFixed(0)}/month!';
      } else {
        recommendation =
            '${cheapest.vehicleName} is your best option for this route.';
      }
    } else {
      recommendation = 'Add more transport options to compare costs.';
    }

    return AiAnalysisResult(
      rankedOptions: ranked,
      confidenceScore: 0.85, // Lower confidence for local calculation
      recommendation: recommendation,
    );
  }
}
