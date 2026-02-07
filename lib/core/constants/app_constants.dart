/// Application-wide constants
class AppConstants {
  AppConstants._();

  // ============ App Info ============

  static const String appName = 'CommuteIQ';
  static const String appTagline = 'AI Commute Cost Saver';
  static const String appVersion = '1.0.0';

  // ============ Free Tier Limits ============

  static const int freeAiInsightsPerDay = 3;
  static const int freeHistoryDays = 7;
  static const int adsAfterCalculations = 3;

  // ============ Pro Features ============

  static const String proMonthlyProductId = 'com.commuteiq.pro.monthly';
  static const String proYearlyProductId = 'com.commuteiq.pro.yearly';

  // ============ AdMob IDs (Test) ============

  static const String bannerAdId = 'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAdId =
      'ca-app-pub-3940256099942544/1033173712';

  // ============ Animation Durations ============

  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 3);

  // ============ UI Constants ============

  static const double buttonHeight = 48;
  static const double buttonRadius = 12;
  static const double cardRadius = 16;
  static const double cardPadding = 16;
  static const double screenPadding = 16;
  static const double minTouchTarget = 44;

  // ============ Typography ============

  static const double h1Size = 28;
  static const double h2Size = 22;
  static const double h3Size = 18;
  static const double bodySize = 16;
  static const double captionSize = 12;

  // ============ Validation ============

  static const double maxDistanceKm = 200;
  static const double minCostPerKm = 0;
  static const int maxWorkDays = 31;
  static const int maxEmergencyContacts = 3;

  // ============ Default Values ============

  static const int defaultWorkDays = 22;
  static const int defaultWorkDaysPerMonth = 22;
  static const int maxVehiclesToCompare = 5;
  static const double defaultPetrolPrice = 100; // ₹ per liter
  static const double defaultDieselPrice = 90;
  static const double defaultCngPrice = 80; // ₹ per kg
  static const double defaultElectricityRate = 8; // ₹ per kWh

  // ============ Cache Keys ============

  static const String userBoxKey = 'user_box';
  static const String routesBoxKey = 'routes_box';
  static const String vehiclesBoxKey = 'vehicles_box';
  static const String historyBoxKey = 'history_box';
  static const String settingsBoxKey = 'settings_box';
  static const String emergencyBoxKey = 'emergency_box';

  // ============ Shared Preferences Keys ============

  static const String themeKey = 'theme_mode';
  static const String localeKey = 'locale';
  static const String onboardingKey = 'onboarding_complete';
  static const String proStatusKey = 'is_pro_user';
  static const String aiUsageKey = 'ai_usage_today';
  static const String calculationCountKey = 'calculation_count';

  // ============ SOS Constants ============

  static const int crashDetectionCountdownSeconds = 30;
  static const double crashGThreshold = 4; // G-force threshold

  // ============ Error Codes ============

  static const String errorOffline = 'E-OFF';
  static const String errorApi = 'E-API';
  static const String errorGps = 'E-GPS';
  static const String errorAuth = 'E-AUTH';
  static const String errorValidation = 'E-VAL';
}
