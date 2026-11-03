import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/widgets/admob/native_ads.dart';
import '../Common/Bold_Text.dart';
import 'Main.dart';

class Categorypage extends StatefulWidget {
  const Categorypage({super.key});

  @override
  State<Categorypage> createState() => _CategorypageState();
}

class _CategorypageState extends State<Categorypage> {
  final List<Map<String, String>> categories = [
    {"title": 'Home', "imagePath": "Assets/Images/homeneimg.jpg"},
    {"title": 'हाथरस शहर', "imagePath": "Assets/Images/hathrasimg.jpg"},
    {"title": 'सादाबाद', "imagePath": "Assets/Images/sadhabadimg.jpg"},
    {"title": 'सिकन्दराराऊ', "imagePath": "Assets/Images/sikhimg.jpg"},
    {"title": 'सासनी', "imagePath": "Assets/Images/sashni.jpg"},
    {"title": 'आसपास', "imagePath": "Assets/Images/nearmeimg.jpg"},
    {"title": 'देश विदेश', "imagePath": "Assets/Images/deshvideshimg.jpg"},
    {"title": 'खेल', "imagePath": "Assets/Images/khelimg.jpg"},
    {"title": 'नौकरियां', "imagePath": "Assets/Images/nokriimg.jpg"},
    {"title": 'प्रमुख रक्त दाता', "imagePath": "Assets/Images/blooddonorimg.jpg"},
    {"title": 'आज के दर्शन', "imagePath": "Assets/Images/todayView.jpg"},
    {"title": 'येलो पेजेस', "imagePath": "Assets/Images/yeloimg.jpg"},
    {"title": 'बस समय', "imagePath": "Assets/Images/Bustimeimg.jpg"},
    {"title": 'रेल समय', "imagePath": "Assets/Images/trainimg.jpg"},
    {"title": 'साहित्य', "imagePath": "Assets/Images/sahitya.jpg"},
    {"title": 'हाथरस-का-इतिहास', "imagePath": "Assets/Images/hathrashistory.jpg"},
    {"title": 'सरकारी योजनाएं', "imagePath": "Assets/Images/sarkariyojna.jpg"},
    {"title": 'खरीद/बिक्री', "imagePath": "Assets/Images/buy.jpg"},
  ];

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              'Assets/Images/app.png',
              height: h * 0.05,
              fit: BoxFit.cover,
            ),
            const Spacer(),
          ],
        ),
        titleSpacing: -40.0,
        leading: Container(),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            BoldText(name: "message".tr, fontsize: 18),
            const SizedBox(height: 6),
            Text(
              "name".tr,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            _buildCategoryGrid(h, w),
            SizedBox(height: (h * 0.1))
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(double h, double w) {
    return Wrap(
      spacing: 0.0,
      runSpacing: 8.0,
      children: List.generate(
        categories.length,
        (index) {
          if (index % 3 == 0 && index != 0) {
            return NativeAdWidget(key: Key('$index'));
          }
          return _buildCategoryItem(index, h, w);
        },
      ),
    );
  }

  Widget _buildCategoryItem(int index, double h, double w) {
    return InkWell(
      onTap: () => Get.to(() => const Main(), arguments: index),
      child: Container(
        height: h * 0.15,
        width: (0.48 * w),
        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 8),
        child: Stack(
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
                child: Image.asset(
                  categories[index]['imagePath'].toString(),
                  width: double.infinity,
                  height: h * 0.14,
                  fit: BoxFit.fill,
                ),
              ),
            ),
            Center(
              child: Text(
                categories[index]['title'].toString(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
