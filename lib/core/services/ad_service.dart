import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../constants/app_constants.dart';

/// Service for managing Google AdMob ads
class AdService {
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isBannerLoaded = false;
  bool _isInterstitialLoaded = false;

  bool get isBannerLoaded => _isBannerLoaded;
  bool get isInterstitialLoaded => _isInterstitialLoaded;
  BannerAd? get bannerAd => _bannerAd;

  /// Load banner ad
  Future<void> loadBannerAd({
    AdSize size = AdSize.banner,
    void Function()? onLoaded,
    void Function(String)? onFailed,
  }) async {
    _bannerAd = BannerAd(
      adUnitId: AppConstants.bannerAdId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _isBannerLoaded = true;
          onLoaded?.call();
        },
        onAdFailedToLoad: (ad, error) {
          _isBannerLoaded = false;
          ad.dispose();
          onFailed?.call(error.message);
        },
        onAdOpened: (ad) {},
        onAdClosed: (ad) {},
      ),
    );

    await _bannerAd?.load();
  }

  /// Load interstitial ad
  Future<void> loadInterstitialAd({
    void Function()? onLoaded,
    void Function(String)? onFailed,
  }) async {
    await InterstitialAd.load(
      adUnitId: AppConstants.interstitialAdId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoaded = true;
          onLoaded?.call();

          // Set up callbacks
          _interstitialAd?.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _isInterstitialLoaded = false;
              // Preload next ad
              loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _isInterstitialLoaded = false;
            },
          );
        },
        onAdFailedToLoad: (error) {
          _isInterstitialLoaded = false;
          onFailed?.call(error.message);
        },
      ),
    );
  }

  /// Show interstitial ad
  Future<void> showInterstitialAd() async {
    if (_isInterstitialLoaded && _interstitialAd != null) {
      await _interstitialAd!.show();
    } else {
      // Try to load if not ready
      await loadInterstitialAd();
    }
  }

  /// Dispose banner ad
  void disposeBannerAd() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _isBannerLoaded = false;
  }

  /// Dispose all ads
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _bannerAd = null;
    _interstitialAd = null;
    _isBannerLoaded = false;
    _isInterstitialLoaded = false;
  }
}
