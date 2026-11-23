import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hathras/config/config.dart';

import 'mobile_ads_initializer.dart';

/// Shows one App Open ad during the first 10 seconds after a cold app launch.
/// Google controls the creative, video length, and when its close control appears.
class AppOpenAdManager with WidgetsBindingObserver {
  AppOpenAdManager._();

  static final AppOpenAdManager instance = AppOpenAdManager._();

  AppOpenAd? _ad;
  DateTime? _loadedAt;
  bool _isShowing = false;
  bool _isLoading = false;
  bool _started = false;
  bool _startupWindowOpen = false;
  Timer? _startupWindowTimer;
  DateTime? _lastShownAt;
  static const Duration _showCooldown = Duration(hours: 4);

  Future<void> start() async {
    if (kIsWeb ||
        !(defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS) ||
        _started) {
      return;
    }
    if (_adUnitId.isEmpty) {
      debugPrint(
          'App Open ads are disabled: configure production ad-unit IDs.');
      return;
    }
    _started = true;
    _startupWindowOpen = true;
    _startupWindowTimer = Timer(const Duration(seconds: 10), () {
      _startupWindowOpen = false;
      if (_lastShownAt == null) {
        _ad?.dispose();
        _ad = null;
        _loadedAt = null;
      }
    });
    WidgetsBinding.instance.addObserver(this);
    final initialized = await initializeMobileAdsSafely();
    if (initialized) _loadAd();
  }

  String get _adUnitId {
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;
    final configuredId =
        isAndroid ? APP_OPEN_AD_UNIT_ID_ANDROID : APP_OPEN_AD_UNIT_ID_IOS;
    // Keep the feature testable until real App Open ad units are configured.
    // Replace the test units with the account's production units before release.
    if (configuredId.isNotEmpty) return configuredId;
    return isAndroid
        ? 'ca-app-pub-3940256099942544/9257395921'
        : 'ca-app-pub-3940256099942544/5575463023';
  }

  void _loadAd() {
    if (kIsWeb || _isLoading || _ad != null) return;
    _isLoading = true;
    AppOpenAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      orientation: AppOpenAd.orientationPortrait,
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          if (_lastShownAt == null && !_startupWindowOpen) {
            ad.dispose();
            return;
          }
          _ad = ad;
          _loadedAt = DateTime.now();
          if (WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.resumed) {
            _showIfAvailable();
          }
        },
        onAdFailedToLoad: (error) {
          _isLoading = false;
          debugPrint('App Open ad failed to load: $error');
          _scheduleRetry();
        },
      ),
    );
  }

  void _scheduleRetry() {
    unawaited(
      Future<void>.delayed(const Duration(seconds: 30), () {
        if (_started && _ad == null) _loadAd();
      }),
    );
  }

  bool get _isAdFresh =>
      _loadedAt != null &&
      DateTime.now().difference(_loadedAt!) < const Duration(hours: 4);

  void _showIfAvailable() {
    if (_isShowing) return;
    // Don't interrupt later navigation if the startup ad was slow to load.
    if (_lastShownAt == null && !_startupWindowOpen) return;
    final lastShownAt = _lastShownAt;
    if (lastShownAt != null &&
        DateTime.now().difference(lastShownAt) < _showCooldown) {
      return;
    }
    final ad = _ad;
    if (ad == null) {
      _loadAd();
      return;
    }
    if (!_isAdFresh) {
      ad.dispose();
      _ad = null;
      _loadedAt = null;
      _loadAd();
      return;
    }

    _isShowing = true;
    _lastShownAt = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => debugPrint('App Open ad shown'),
      onAdDismissedFullScreenContent: (shownAd) {
        shownAd.dispose();
        _ad = null;
        _loadedAt = null;
        _isShowing = false;
        _loadAd();
      },
      onAdFailedToShowFullScreenContent: (shownAd, error) {
        debugPrint('App Open ad failed to show: $error');
        shownAd.dispose();
        _ad = null;
        _loadedAt = null;
        _isShowing = false;
        _loadAd();
      },
    );
    ad.show();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        (_lastShownAt != null || _startupWindowOpen)) {
      _showIfAvailable();
    }
  }
}
