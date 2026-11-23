// ignore_for_file: library_private_types_in_public_api

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/Languages.dart';
import 'package:hathras/UI/Main.dart';
import 'package:provider/provider.dart';

import 'Common/Provider.dart';
import 'Common/Shared_pref.dart';
import 'UI/Category.dart';
import 'UI/TABS/AProvider.dart';
import 'widgets/admob/mobile_ads_initializer.dart';
import 'widgets/admob/app_open_ads.dart';
import 'Common/notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Ads are optional; launch the app even when the ads service is unavailable.
  unawaited(initializeMobileAdsSafely().then<void>((_) {}));
  unawaited(AppOpenAdManager.instance.start());
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => StateControllerA()),
        ChangeNotifierProvider(create: (context) => StateControllerB()),
        ChangeNotifierProvider(create: (context) => FontSizeNotifier()),
        ChangeNotifierProvider(create: (context) => UiProvider()..init()),
      ],
      child: const MyApp(),
    ),
  );
  unawaited(NotificationService.instance.initialize());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    disableCapture();
  }

  // Method to disable screen capture
  void disableCapture() async {
    // await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UiProvider>(
      builder: (context, UiProvider notifier, child) {
        return GetMaterialApp(
          locale: const Locale("en", "US"),
          fallbackLocale: const Locale('en', 'US'),
          translations: Languages(),
          themeMode: notifier.isDark ? ThemeMode.dark : ThemeMode.light,
          darkTheme: notifier.darkTheme,
          theme: notifier.lightTheme,
          debugShowCheckedModeBanner: false,
          home: const Main(),
        );
      },
    );
  }
}
