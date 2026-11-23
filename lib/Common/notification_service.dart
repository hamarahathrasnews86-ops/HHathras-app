import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:hathras/firebase_options.dart';

const _newsTopic = 'hamara_hathras_news';
const _notificationsPreferenceKey = 'news_notifications_enabled';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase configuration may not be installed yet for this build.
  }
}

/// Manages opt-in subscriptions to WordPress news publication notifications.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  bool _available = false;
  bool _enabled = false;
  bool _listenersAttached = false;
  Future<void>? _initialization;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;

  bool get isAvailable => _available;
  bool get isEnabled => _enabled;

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    if (kIsWeb) return;
    final preferences = await SharedPreferences.getInstance();
    _enabled = preferences.getBool(_notificationsPreferenceKey) ?? false;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _available = true;
      FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      if (!_listenersAttached) {
        _foregroundSubscription = FirebaseMessaging.onMessage.listen(
          _showForegroundMessage,
        );
        _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
          _handleNotificationTap,
        );
        _listenersAttached = true;
      }

      if (_enabled) {
        final settings = await FirebaseMessaging.instance.getNotificationSettings();
        final allowed =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
                settings.authorizationStatus == AuthorizationStatus.provisional;
        if (allowed) {
          await FirebaseMessaging.instance.subscribeToTopic(_newsTopic);
        } else {
          _enabled = false;
          await preferences.setBool(_notificationsPreferenceKey, false);
        }
      }
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) _handleNotificationTap(initialMessage);
    } catch (error) {
      _available = false;
      _enabled = false;
      _initialization = null;
      debugPrint('Push notifications unavailable: $error');
    }
  }

  Future<bool> setEnabled(bool enabled) async {
    await initialize();
    if (!_available) return false;
    try {
      if (enabled) {
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        final allowed =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
                settings.authorizationStatus == AuthorizationStatus.provisional;
        if (!allowed) return false;
        await FirebaseMessaging.instance.subscribeToTopic(_newsTopic);
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic(_newsTopic);
      }
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_notificationsPreferenceKey, enabled);
      _enabled = enabled;
      return true;
    } catch (error) {
      debugPrint('Could not update push notification preference: $error');
      return false;
    }
  }

  void _showForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Hamara Hathras';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        'New news has been published.';
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      title,
      body,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 6),
      onTap: (_) => _handleNotificationTap(message),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    final link = Uri.tryParse(message.data['link']?.toString() ?? '');
    if (link == null ||
        link.scheme != 'https' ||
        !(link.host == 'hamarahathras.com' ||
            link.host.endsWith('.hamarahathras.com'))) {
      return;
    }
    Get.to(
      () => _NewsNotificationArticlePage(
        title: message.notification?.title ??
            message.data['title']?.toString() ??
            'Hamara Hathras',
        url: link,
      ),
    );
  }

  Future<void> dispose() async {
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
  }
}

class _NewsNotificationArticlePage extends StatefulWidget {
  const _NewsNotificationArticlePage({required this.title, required this.url});

  final String title;
  final Uri url;

  @override
  State<_NewsNotificationArticlePage> createState() =>
      _NewsNotificationArticlePageState();
}

class _NewsNotificationArticlePageState
    extends State<_NewsNotificationArticlePage> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..loadRequest(widget.url);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title, maxLines: 1)),
        body: WebViewWidget(controller: _controller),
      );
}
