/// CommuteIQ - AI Commute Cost Analyzer & Predictor
///
/// A production-grade Flutter mobile application that analyzes daily commute
/// routes and transport modes, calculates actual travel costs, and uses
/// AI-based prediction to recommend the cheapest and best commute option.
///
/// Features:
/// - Commute route & transport mode input
/// - Cost calculation engine with comprehensive formulas
/// - AI-powered recommendations
/// - Free/Pro monetization model with AdMob integration
/// - 50+ language localization support
/// - Safety features with emergency SOS
/// - Health & wellness tracking
/// - Clean Architecture with Riverpod state management
///
/// Author: CommuteIQ Team
/// Version: 1.0.0

library commute_iq;

export 'core/constants/app_colors.dart';
export 'core/constants/app_constants.dart';
export 'core/constants/supported_locales.dart';
export 'core/errors/exceptions.dart';
export 'core/errors/failures.dart';
export 'core/router/app_router.dart';
export 'core/services/api_client.dart';
export 'core/services/local_storage.dart';
export 'features/analysis/logic/cost_calculator.dart';
export 'features/commute_input/domain/entities/commute_route.dart';
export 'features/commute_input/domain/entities/vehicle.dart';
export 'shared/themes/app_theme.dart';
