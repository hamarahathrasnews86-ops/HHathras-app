// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hathras/config/config.dart';
import 'package:shimmer/shimmer.dart'; // Import shimmer package

class NativeAdWidget extends StatefulWidget {
  final double? height;
  final double? width;
  final BoxConstraints? constraints;
  const NativeAdWidget({this.height, this.constraints, super.key, this.width});

  @override
  _NativeAdWidgetState createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  NativeAd? _nativeAd;
  bool _isAdLoaded = false;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (!kIsWeb) {
        _loadNativeAd();
      }
    });
  }

  void _loadNativeAd() {
    _nativeAd = NativeAd(
      adUnitId: NATIVE_AD_UNIT_ID,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _isAdLoaded = true;
            isError = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Native ad failed to load: $error');
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            isError = true;
            _isAdLoaded = false;
          });
          ad.dispose();
        },
        onAdOpened: (ad) => debugPrint('Native ad opened'),
        onAdClosed: (ad) => debugPrint('Native ad closed'),
        onAdImpression: (ad) => debugPrint('Native ad impression'),
        onAdClicked: (ad) => debugPrint('Native ad clicked'),
      ),
      nativeAdOptions: NativeAdOptions(
        mediaAspectRatio: MediaAspectRatio.square,
        adChoicesPlacement: AdChoicesPlacement.topRightCorner,
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        cornerRadius: 10.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: Colors.blue,
          style: NativeTemplateFontStyle.monospace,
          size: 16.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black,
          backgroundColor: Colors.white,
          style: NativeTemplateFontStyle.monospace,
          size: 16.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black54,
          backgroundColor: Colors.white,
          style: NativeTemplateFontStyle.monospace,
          size: 14.0,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black54,
          backgroundColor: Colors.white,
          style: NativeTemplateFontStyle.monospace,
          size: 12.0,
        ),
      ),
    )..load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();
    if (isError) return const SizedBox.shrink();

    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Container(
      height: widget.height ?? (h * 0.15),
      width: widget.width ?? (0.48 * w),
      constraints: widget.constraints,
      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 12),
      child: _isAdLoaded
          ? ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AdWidget(ad: _nativeAd!),
            )
          : Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: widget.height ?? (h * 0.144),
                  width: widget.width ?? (0.425 * w),
                  constraints: widget.constraints,
                  decoration: const BoxDecoration(color: Colors.white),
                ),
              ),
            ),
    );
  }
}
