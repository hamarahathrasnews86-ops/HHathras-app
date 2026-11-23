import 'package:flutter/material.dart';
import 'package:hathras/Common/Bold_Text2.dart';
import 'package:hathras/Common/Plain_Text.dart';
import 'package:hathras/UI/Auth/Login_Page.dart';
import 'package:get/get.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/UI/PrivacyPolicy.dart';
import 'package:provider/provider.dart';
import '../Common/Bold_Text.dart';
import '../Common/Provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../Common/notification_service.dart';

import 'TABS/AProvider.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  // void initState() {
  //   super.initState();
  //   // Ensure that SharedPreferences is initialized before using it
  //   Provider.of<UiProvider>(context, listen: false).initPrefs();
  // }
  final List<Map<String, String>> languages = [
    {'label': 'English', 'locale': 'en', 'country': 'US'},
    {'label': 'हिन्दी', 'locale': 'hi', 'country': 'IN'},
  ];
  bool isDark = false;
  // Variable to hold the currently selected language
  String selectedLanguage = 'English';
  bool isOn = false;
  bool _notificationBusy = false;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.initialize().then((_) {
      if (mounted)
        setState(() => isOn = NotificationService.instance.isEnabled);
    });
  }

  void toggleButton() {
    setState(() {
      isOn = !isOn;
    });
  }

  Future<void> _setNewsNotifications(bool enabled) async {
    if (_notificationBusy) return;
    setState(() => _notificationBusy = true);
    final updated = await NotificationService.instance.setEnabled(enabled);
    if (!mounted) return;
    setState(() {
      _notificationBusy = false;
      isOn = updated && NotificationService.instance.isEnabled;
    });
    if (!updated) {
      final message = NotificationService.instance.isAvailable
          ? 'Please allow notifications in your device settings.'
          : 'Push notifications are not configured for this app yet.';
      Get.snackbar('Notifications', message);
    }
  }

  ShareText() {
    Share.share('https://hamarahathras.com');
  }

  Future<void> _launchFameweb() async {
    await launchUrl(
      Uri.parse('https://fameweb.in'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fontSizeNotifier = Provider.of<FontSizeNotifier>(context);
    return Scaffold(
        appBar: const CustomAppBar(),
        // appBar: AppBar(
        //   elevation: 10,
        //   backgroundColor: Colors.red.shade100,
        //   title: Row(
        //     mainAxisAlignment: MainAxisAlignment.start,
        //     children: [
        //       Image.asset(
        //         'Assets/Images/app.png',
        //         height: h * 0.05,
        //         fit: BoxFit.cover,
        //         color: Colors.black,
        //       ),
        //       Spacer(), // This pushes everything to the left
        //     ],
        //   ),
        //   titleSpacing: -40.0,
        //   leading: Container(),
        // ),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BoldText2(
                  name: "set".tr,
                  fontsize: fontSizeNotifier.fontSize,
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
                Consumer<UiProvider>(
                  builder: (context, notifier, child) {
                    return ListTile(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (BuildContext context) {
                            return Container(
                              height: 180,
                              child: Column(
                                children: [
                                  const SizedBox(height: 10),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black12,
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    width: 90,
                                    height: 8,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Choose Language',
                                    style: TextStyle(
                                      fontSize: fontSizeNotifier.fontSize,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  ListTile(
                                    title: Text(
                                      '🇺🇸  English',
                                      style: TextStyle(
                                        fontSize: fontSizeNotifier.fontSize,
                                        color: Colors.black,
                                      ),
                                    ),
                                    onTap: () {
                                      var locale = const Locale('en', 'US');
                                      Get.updateLocale(locale);
                                      Navigator.pop(context);
                                    },
                                  ),
                                  ListTile(
                                    title: Text(
                                      '🇮🇳  हिंदी',
                                      style: TextStyle(
                                        fontSize: fontSizeNotifier.fontSize,
                                        color: Colors.black,
                                      ),
                                    ),
                                    onTap: () {
                                      var locale = const Locale('hi', 'IN');
                                      Get.updateLocale(locale);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      leading: const Icon(Icons.language),
                      title: Text(
                        Get.locale?.languageCode == "en" ? "English" : "हिंदी",
                        style: TextStyle(fontSize: fontSizeNotifier.fontSize),
                      ),
                      subtitle: Text(
                        "ChooseLan".tr,
                        style: TextStyle(fontSize: fontSizeNotifier.fontSize),
                      ),
                    );
                  },
                ),
                Consumer<UiProvider>(
                  builder: (context, notifier, child) {
                    return ListTile(
                        leading: const Icon(Icons.dark_mode),
                        title: Text(
                          "theme".tr,
                          style: TextStyle(fontSize: fontSizeNotifier.fontSize),
                        ),
                        subtitle: Text(
                          "Choose".tr,
                          style: TextStyle(fontSize: fontSizeNotifier.fontSize),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            notifier.isDark
                                ? Icons.toggle_on_outlined
                                : Icons.toggle_off,
                            color: notifier.isDark ? Colors.white : Colors.grey,
                            size: 60.0, // Adjust size as needed
                          ),
                          onPressed: () {
                            notifier.changeTheme(); // Toggle the theme
                          },
                        ));
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  onTap: _notificationBusy
                      ? null
                      : () => _setNewsNotifications(!isOn),
                  leading: const Icon(Icons.notifications),
                  title: Text(
                    "notification".tr, // Replace with translation if needed
                    style: TextStyle(
                        fontSize: fontSizeNotifier
                            .fontSize), // Adjust fontSize as needed
                  ),
                  subtitle: Text(
                    "Noti".tr, // Replace with translation if needed
                    style: TextStyle(
                        fontSize: fontSizeNotifier
                            .fontSize), // Adjust fontSize as needed
                  ),
                  trailing: Switch(
                    value: isOn,
                    onChanged: _notificationBusy ? null : _setNewsNotifications,
                    activeThumbColor: Colors.red,
                  ),
                ),
                ListTile(
                  leading:
                      BoldText(name: "A", fontsize: fontSizeNotifier.fontSize),
                  title: Text(
                    "Arti".tr,
                  ),
                  subtitle: Text(
                    "Adjust".tr,
                    style: TextStyle(fontSize: fontSizeNotifier.fontSize),
                  ),
                ),
                Slider(
                  value: fontSizeNotifier.fontSize,
                  min: 10.0,
                  max: 20.0,
                  divisions: 40,
                  label: fontSizeNotifier.fontSize.round().toString(),
                  onChanged: (value) {
                    fontSizeNotifier.setFontSize(value);
                  },
                ),
                PlainText(
                  name: "Others",
                  fontsize: fontSizeNotifier.fontSize,
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
                ListTile(
                  leading: Icon(
                    Icons.share,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                  title: Text(
                    "Share".tr,
                    style: TextStyle(
                      fontSize: fontSizeNotifier.fontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  onTap: () {
                    ShareText();
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.message,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                  title: Text(
                    "rate".tr,
                    style: TextStyle(
                      fontSize: fontSizeNotifier.fontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  onTap: _launchURL,
                ),
                ListTile(
                  leading: Icon(
                    Icons.book,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  title: Text(
                    "tnc".tr,
                    style: TextStyle(
                      fontSize: fontSizeNotifier.fontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  onTap: () {
                    Get.to(() => const PrivacyPolicy());
                  },
                ),
                const SizedBox(height: 20),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text(
                          'App designed and developed by ',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        InkWell(
                          onTap: _launchFameweb,
                          child: Text(
                            'fameweb.in',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  void _launchURL() async {
    final Uri url = Uri.parse(
        'https://play.google.com/store/apps/details?id=hamarahathras.com');
    if (!await launchUrl(url)) {
      print('Could not launch $url');
    }
  }
}
