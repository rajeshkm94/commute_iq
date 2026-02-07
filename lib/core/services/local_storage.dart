import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Local storage service using SharedPreferences
class LocalStorage {
  /// Initialize with SharedPreferences instance
  factory LocalStorage(SharedPreferences prefs) {
    _instance ??= LocalStorage._(prefs);
    return _instance!;
  }

  LocalStorage._(this._prefs);
  static LocalStorage? _instance;
  final SharedPreferences _prefs;

  /// Get singleton instance (must be initialized first)
  static LocalStorage get instance {
    if (_instance == null) {
      throw StateError(
          'LocalStorage not initialized. Call LocalStorage(prefs) first.',);
    }
    return _instance!;
  }

  // ============ Async convenience methods for presentation layer ============

  /// Get pro status (async for consistency with presentation layer)
  Future<bool> getIsPro() async => isProUser();

  /// Get remaining AI requests for today
  Future<int> getAIRequestsRemaining() async {
    if (isProUser()) return 999; // Unlimited for pro
    final used = getAiUsageToday();
    return (AppConstants.freeAiInsightsPerDay - used)
        .clamp(0, AppConstants.freeAiInsightsPerDay);
  }

  /// Decrement AI requests
  Future<void> decrementAIRequests() async {
    await incrementAiUsage();
  }

  // ============ Theme ============

  Future<bool> setThemeMode(String mode) {
    return _prefs.setString(AppConstants.themeKey, mode);
  }

  String? getThemeMode() {
    return _prefs.getString(AppConstants.themeKey);
  }

  // ============ Locale ============

  Future<bool> setLocale(String locale) {
    return _prefs.setString(AppConstants.localeKey, locale);
  }

  String? getLocale() {
    return _prefs.getString(AppConstants.localeKey);
  }

  // ============ Onboarding ============

  Future<bool> setOnboardingComplete({required bool complete}) {
    return _prefs.setBool(AppConstants.onboardingKey, complete);
  }

  bool isOnboardingComplete() {
    return _prefs.getBool(AppConstants.onboardingKey) ?? false;
  }

  // ============ Pro Status ============

  Future<bool> setProStatus({required bool isPro}) {
    return _prefs.setBool(AppConstants.proStatusKey, isPro);
  }

  /// Set pro status (alias)
  Future<bool> setIsPro({required bool isPro}) => setProStatus(isPro: isPro);

  bool isProUser() {
    return _prefs.getBool(AppConstants.proStatusKey) ?? false;
  }

  /// Set pro product ID
  Future<bool> setProProductId(String productId) {
    return _prefs.setString('pro_product_id', productId);
  }

  String? getProProductId() {
    return _prefs.getString('pro_product_id');
  }

  /// Set pro purchase date
  Future<bool> setProPurchaseDate(DateTime date) {
    return _prefs.setString('pro_purchase_date', date.toIso8601String());
  }

  DateTime? getProPurchaseDate() {
    final dateStr = _prefs.getString('pro_purchase_date');
    return dateStr != null ? DateTime.tryParse(dateStr) : null;
  }

  // ============ AI Usage ============

  Future<bool> setAiUsageToday(int count) {
    return _prefs.setInt(AppConstants.aiUsageKey, count);
  }

  int getAiUsageToday() {
    return _prefs.getInt(AppConstants.aiUsageKey) ?? 0;
  }

  Future<bool> incrementAiUsage() {
    final current = getAiUsageToday();
    return setAiUsageToday(current + 1);
  }

  bool canUseAi() {
    if (isProUser()) return true;
    return getAiUsageToday() < AppConstants.freeAiInsightsPerDay;
  }

  Future<void> resetAiUsageIfNewDay() async {
    final lastReset = _prefs.getString('ai_usage_date');
    final today = DateTime.now().toIso8601String().split('T')[0];

    if (lastReset != today) {
      await setAiUsageToday(0);
      await _prefs.setString('ai_usage_date', today);
    }
  }

  // ============ Calculation Count (for ads) ============

  Future<bool> setCalculationCount(int count) {
    return _prefs.setInt(AppConstants.calculationCountKey, count);
  }

  int getCalculationCount() {
    return _prefs.getInt(AppConstants.calculationCountKey) ?? 0;
  }

  Future<bool> incrementCalculationCount() {
    final current = getCalculationCount();
    return setCalculationCount(current + 1);
  }

  bool shouldShowInterstitial() {
    if (isProUser()) return false;
    return getCalculationCount() > 0 &&
        getCalculationCount() % AppConstants.adsAfterCalculations == 0;
  }

  // ============ User Currency ============

  Future<bool> setCurrency(String currencyCode) {
    return _prefs.setString('currency_code', currencyCode);
  }

  String getCurrency() {
    return _prefs.getString('currency_code') ?? 'INR';
  }

  // ============ Default Values ============

  Future<bool> setDefaultPetrolPrice(double price) {
    return _prefs.setDouble('default_petrol_price', price);
  }

  double getDefaultPetrolPrice() {
    return _prefs.getDouble('default_petrol_price') ??
        AppConstants.defaultPetrolPrice;
  }

  Future<bool> setDefaultDieselPrice(double price) {
    return _prefs.setDouble('default_diesel_price', price);
  }

  double getDefaultDieselPrice() {
    return _prefs.getDouble('default_diesel_price') ??
        AppConstants.defaultDieselPrice;
  }

  Future<bool> setDefaultWorkDays(int days) {
    return _prefs.setInt('default_work_days', days);
  }

  int getDefaultWorkDays() {
    return _prefs.getInt('default_work_days') ?? AppConstants.defaultWorkDays;
  }

  // ============ Generic Methods ============

  Future<bool> setString(String key, String value) {
    return _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<bool> setInt(String key, int value) {
    return _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  Future<bool> setDouble(String key, double value) {
    return _prefs.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  Future<bool> setBool(String key, {required bool value}) {
    return _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  Future<bool> remove(String key) {
    return _prefs.remove(key);
  }

  Future<bool> clear() {
    return _prefs.clear();
  }

  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }
}
