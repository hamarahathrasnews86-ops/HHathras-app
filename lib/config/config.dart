// ignore_for_file: constant_identifier_names

import 'package:flutter/foundation.dart';

const String BANNER_AD_UNIT_ID = kReleaseMode
    ? "ca-app-pub-5043520248033620/2206960584"
    : "ca-app-pub-3940256099942544/6300978111";
const String NATIVE_AD_UNIT_ID = kReleaseMode
    ? "ca-app-pub-5043520248033620/4592886126"
    : "ca-app-pub-3940256099942544/2247696110";

// Google's test units are used until production App Open units are supplied.
// Replace these defaults with real App Open ad-unit IDs before publishing a
// release that should earn ad revenue.
const String APP_OPEN_AD_UNIT_ID_ANDROID = String.fromEnvironment(
  'APP_OPEN_AD_UNIT_ID_ANDROID',
  // Keep production free of Google's test creative until a real unit is set.
  defaultValue: '',
);
const String APP_OPEN_AD_UNIT_ID_IOS = String.fromEnvironment(
  'APP_OPEN_AD_UNIT_ID_IOS',
  defaultValue: '',
);
