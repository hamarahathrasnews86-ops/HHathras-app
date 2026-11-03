import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/widgets/admob/banner_ads.dart';
import 'package:hathras/widgets/admob/native_ads.dart';
import '../Common/Bold_Text.dart';
import 'Main.dart';

class MyCat extends StatefulWidget {
  @override
  State<MyCat> createState() => _MyCatState();
}

class _MyCatState extends State<MyCat> {
  final List<String> tabTitles = [
    'Home',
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

  final List<String> imagePaths = [
    "Assets/Images/homeneimg.jpg",
    "Assets/Images/hathrasimg.jpg",
    "Assets/Images/sadhabadimg.jpg",
    "Assets/Images/sikhimg.jpg",
    "Assets/Images/sashni.jpg",
    "Assets/Images/nearmeimg.jpg",
    "Assets/Images/deshvideshimg.jpg",
    "Assets/Images/khelimg.jpg",
    "Assets/Images/nokriimg.jpg",
    "Assets/Images/blooddonorimg.jpg",
    "Assets/Images/todayView.jpg",
    "Assets/Images/yeloimg.jpg",
    "Assets/Images/Bustimeimg.jpg",
    "Assets/Images/trainimg.jpg",
    "Assets/Images/sahitya.jpg",
    "Assets/Images/hathrashistory.jpg",
    "Assets/Images/sarkariyojna.jpg",
    "Assets/Images/buy.jpg",
  ];

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: CustomAppBar(),
      // appBar: AppBar(
      //   backgroundColor: Colors.black,
      //   title: Row(
      //     mainAxisAlignment: MainAxisAlignment.start,
      //     children: [
      //       Image.asset('Assets/Images/app.png', height: h * 0.05, fit: BoxFit.cover),
      //       const Spacer(),
      //     ],
      //   ),
      //   titleSpacing: -40.0,
      //   leading: Container(),
      // ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            BoldText(name: "message".tr, fontsize: 18),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.center,
              child: Text(
                "name".tr,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 0.0,
              runSpacing: 8.0,
              children: List.generate(
                tabTitles.length,
                (index) {
                  if (index % 3 == 0 && index != 0) {
                    return NativeAdWidget(key: Key('$index'));
                  }
                  return InkWell(
                    onTap: () => Get.to(() => const Home(), arguments: index),
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 100,
                        maxWidth: w / 2 - 8,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 12),
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: double.infinity,
                                  height: h * 0.14,
                                  color: Colors.black,
                                ),
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Opacity(
                                  opacity: 0.5,
                                  child: Image.asset(imagePaths[index], width: double.infinity, height: h * 0.14, fit: BoxFit.fill),
                                ),
                              ),
                              Center(
                                child: Text(
                                  tabTitles[index],
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // bottomNavigationBar: const BannerAdWidget(),
    );
  }
}
