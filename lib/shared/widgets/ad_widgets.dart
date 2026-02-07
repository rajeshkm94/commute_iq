import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/injection_container.dart';

/// Banner ad widget
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({
    super.key,
    this.adSize = AdSize.banner,
  });
  final AdSize adSize;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  final _adService = getIt<AdService>();
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  Future<void> _loadAd() async {
    await _adService.loadBannerAd(
      size: widget.adSize,
      onLoaded: () {
        if (mounted) {
          setState(() => _isLoaded = true);
        }
      },
    );
  }

  @override
  void dispose() {
    _adService.disposeBannerAd();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _adService.bannerAd == null) {
      return SizedBox(
        height: widget.adSize.height.toDouble(),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return SizedBox(
      width: widget.adSize.width.toDouble(),
      height: widget.adSize.height.toDouble(),
      child: AdWidget(ad: _adService.bannerAd!),
    );
  }
}

/// Container that shows banner ad at bottom for free users
class AdContainer extends StatelessWidget {
  const AdContainer({
    super.key,
    this.child,
    this.showAd = true,
    this.height,
  });
  final Widget? child;
  final bool showAd;
  final double? height;

  @override
  Widget build(BuildContext context) {
    // If no child provided, just return a banner ad with optional height
    if (child == null) {
      if (!showAd) return const SizedBox.shrink();
      return SizedBox(
        height: height,
        child: const SafeArea(
          top: false,
          child: BannerAdWidget(),
        ),
      );
    }

    if (!showAd) return child!;

    return Column(
      children: [
        Expanded(child: child!),
        const SafeArea(
          top: false,
          child: BannerAdWidget(),
        ),
      ],
    );
  }
}
