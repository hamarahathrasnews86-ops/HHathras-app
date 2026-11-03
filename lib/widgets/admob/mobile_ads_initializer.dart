import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

Future<bool>? _mobileAdsInitialization;

/// Initializes AdMob without making app startup depend on the ads service.
Future<bool> initializeMobileAdsSafely() {
  return _mobileAdsInitialization ??= _initializeMobileAds();
}

Future<bool> _initializeMobileAds() async {
  if (kIsWeb) return false;

  try {
    await MobileAds.instance.initialize().timeout(const Duration(seconds: 12));
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        testDeviceIds: [
          '39993B5D5B157F783FD9BBD53696A98D',
          'B3EEABB8EE11C2BE770B684D95219ECB',
        ],
      ),
    );
    return true;
  } catch (error) {
    debugPrint('AdMob initialization failed; continuing without ads: $error');
    return false;
  }
}
