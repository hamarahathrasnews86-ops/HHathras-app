// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hathras/config/config.dart';
import 'mobile_ads_initializer.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  _BannerAdWidgetState createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && kReleaseMode) {
      _loadBannerWhenReady();
    }
  }

  Future<void> _loadBannerWhenReady() async {
    if (await initializeMobileAdsSafely() && mounted) {
      _loadBannerAd();
    }
  }

  void _loadBannerAd() {
    try {
      _bannerAd = BannerAd(
        adUnitId: BANNER_AD_UNIT_ID,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _isBannerAdLoaded = true);
          },
          onAdFailedToLoad: (_, error) {
            debugPrint('Banner ad failed to load: $error');
            if (mounted) setState(() => isError = true);
          },
        ),
        size: AdSize.banner,
      );

      _bannerAd!.load();
    } catch (error) {
      debugPrint('Banner ad could not be loaded: $error');
      if (mounted) setState(() => isError = true);
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();
    if (isError) return const SizedBox.shrink();
    return _isBannerAdLoaded
        ? Container(
            color: Colors.transparent, // Make background transparent
            height: 50, // Adjust height as needed
            width: double.infinity,
            child: AdWidget(ad: _bannerAd!),
          )
        : const SizedBox.shrink();
  }
}
