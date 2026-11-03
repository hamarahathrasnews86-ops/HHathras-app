// ignore_for_file: deprecated_member_use

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hathras/UI/Main.dart';
import 'package:hathras/widgets/admob/banner_ads.dart';
import 'TABS/Hathras_City.dart';
import 'TABS/Nearme.dart';
import 'TABS/Bus_Time.dart';
import 'TABS/CountriesNews.dart';
import 'TABS/Games.dart';
import 'TABS/Hathras_history.dart';
import 'TABS/JOBS.dart';
import 'TABS/NBPS.dart';
import 'TABS/Sashni.dart';
import 'TABS/Sikandrau.dart';
import 'TABS/Yellow_Pages.dart';
import 'TABS/Today_News.dart';
import 'TABS/Train_time.dart';
import 'TABS/SadhaBad.dart';
import 'TABS/Blood_Donor.dart';
import 'TABS/FirstTab.dart';
import 'TABS/Sahitya_Tab.dart';
import 'TABS/Buy.dart';
import 'TABS/Sarkariyojna.dart';
import 'package:url_launcher/url_launcher.dart';

import 'TABS/Yellow_Pages2.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  // final ScrollController scrollController = ScrollController();
  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  late TabController tabController;

  @override
  void initState() {
    super.initState();
    final int initialIndex =
        Get.arguments ?? 0; // Get the passed index or default to 0
    tabController = TabController(
        length: 18,
        vsync: this,
        initialIndex: initialIndex); // Set the initial index
  }

  void navigateToTab(int tabIndex) {
    tabController.animateTo(tabIndex);
  }

  Widget _buildLogo(double h) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          child: Image.asset('Assets/Images/app.png',
              height: h * 0.04, fit: BoxFit.cover),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return WillPopScope(
      onWillPop: () async {
        return await showDialog<bool>(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Exit App'),
                  content: const Text('Do you really want to exit the app?'),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pop(false), // Do not exit
                      child: const Text('No'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true), // Exit
                      child: const Text('Yes'),
                    ),
                  ],
                );
              },
            ) ??
            false; // Default to false if dialog is dismissed
      },
      child: Scaffold(
        appBar: const CustomAppBar(),
        body: Column(
          children: [
            SizedBox(
              child: Material(
                color: isDark ? const Color(0xFF121212) : Colors.white,
                child: TabBar(
                  isScrollable: true,
                  controller: tabController,
                  tabAlignment: TabAlignment.start,
                  indicatorColor: Colors.red,
                  labelColor: isDark ? Colors.redAccent : Colors.red,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 0),
                  indicator: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.red,
                        width: 4.0,
                      ),
                    ),
                  ),
                  unselectedLabelColor:
                      isDark ? Colors.white70 : Colors.black87,
                  labelStyle: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                  unselectedLabelStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                  tabs: List.generate(
                    18,
                    (index) => buildTabBar(getTabLabel(index), index, isDark),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: [
                  const MyHome(),
                  const Hathras_City(),
                  const SadhaBad(),
                  const Sikandrau(),
                  const Sashni(),
                  const Nearme(),
                  const Countries(),
                  const Games(),
                  const JOBS(),
                  const Blood_Donor(),
                  const Todays_News(),
                  const Yellow_Pages2(),
                  const Bus_Time(),
                  const Train_Time(),
                  const Sahitya(),
                  const Hathras_History(),
                  const Sarkariyojna(),
                  Buy()
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTabBar(String label, int index, bool isDark) {
    return Tab(
      child: Container(
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Center(
          child: AnimatedBuilder(
            animation: tabController,
            builder: (context, child) => Text(
              label,
              style: TextStyle(
                color: tabController.index == index
                    ? (isDark ? Colors.redAccent : Colors.red)
                    : (isDark ? Colors.white : Colors.black87),
                fontSize: tabController.index == index ? 14 : 13,
                fontWeight: tabController.index == index
                    ? FontWeight.bold
                    : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String getTabLabel(int index) {
    const tabLabels = [
      'होम',
      'हाथरस शहर',
      'सादाबाद',
      'सिकन्दराराऊ',
      'सासनी',
      'आसपास',
      'देश विदेश',
      'खेल',
      'नौकरियां',
      'प्रमुख रक्त दाता',
      'आज के दर्शन',
      'येलो पेजेस',
      'बस समय',
      'रेल समय',
      'साहित्य',
      'हाथरस-का-इतिहास',
      'सरकारी योजनाएं',
      'खरीद/बिक्री'
    ];
    return tabLabels[index];
  }
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isBackBtn;
  const CustomAppBar({
    Key? key,
    this.isBackBtn = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.red,
      elevation: 20,
      // leadingWidth: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (isBackBtn)
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Icon(Icons.arrow_back),
              ),
            ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Image.asset(
              'Assets/Images/app.png',
              height: (MediaQuery.of(context).size.height) * 0.05,
              color: Colors.white,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () async {
            final Uri url = Uri.parse(
                'https://youtube.com/@hamarahathras?si=EgvPKqu43FC1q_6R');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/utube.png',
            height: 25,
            width: 25,
          ),
        ),
        IconButton(
          onPressed: () async {
            final Uri url = Uri.parse(
                'https://www.instagram.com/hamarahathras?igsh=MWVpeWxnbnY1YzdxeQ==');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/insta.png',
            height: 25,
            width: 25,
          ),
        ),
        IconButton(
          onPressed: () async {
            final Uri url =
                Uri.parse('https://www.facebook.com/hathrashamaranews');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/faceimg.png',
            height: 25,
            width: 25,
          ),
        ),
        IconButton(
          onPressed: () async {
            final Uri url = Uri.parse('https://x.com/Hamara_Hathras?s=08');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/twitimg.png',
            height: 25,
            width: 25,
          ),
        ),
        const SizedBox(width: 10),
      ],
      titleSpacing: -40.0,
      leading: Container(),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
