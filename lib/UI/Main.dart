// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:hathras/UI/Auth/Login_Page.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/UI/DashBoard.dart';
import 'package:hathras/UI/MyCat.dart';
import 'package:hathras/UI/Setting.dart';
import 'package:hathras/UI/mydart.dart';
import 'package:hathras/widgets/admob/banner_ads.dart';

import 'BottomBar1.dart';
import 'Category.dart';
import 'Search.dart';

import 'package:get/get.dart';

class Main extends StatefulWidget {
  const Main({super.key, this.initialCategoryId});

  final int? initialCategoryId;

  @override
  State<Main> createState() => _MainState();
}

class _MainState extends State<Main> {
  int _currentIndex = 0;
  late final List<Widget> _widgetList;

  @override
  void initState() {
    super.initState();
    _widgetList = [
      Home(initialCategoryId: widget.initialCategoryId),
      MyCat(onCategorySelected: _openCategory),
      const Helo(),
      const Setting(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openCategory(int categoryId) {
    setState(() {
      _widgetList[0] = Home(
        key: ValueKey('home-category-$categoryId'),
        initialCategoryId: categoryId,
      );
      _currentIndex = 0;
    });
  }

  Future<bool> _onWillPop() async {
    if (_currentIndex != 0) {
      // If we're not on the home page, go back to the home page
      setState(() {
        _currentIndex = 0;
      });
      return false; // Prevents immediate app exit
    } else {
      // If we're on the home page, allow the back button to exit the app
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? const Color(0xFF1C1B1F) : Colors.white;
    final unselectedColor = isDark ? Colors.white70 : Colors.black;
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Column(
          children: [
            Flexible(child: _widgetList[_currentIndex]),
            SafeArea(top: false, child: const BannerAdWidget()),
          ],
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BottomNavigationBar(
              backgroundColor: surfaceColor,
              currentIndex: _currentIndex,
              onTap: (index) {
                _onItemTapped(index);
              },
              type: BottomNavigationBarType.fixed,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              items: [
                BottomNavigationBarItem(
                  label: 'hommeee'.tr,
                  icon: const Icon(Icons.home),
                ),
                BottomNavigationBarItem(
                  label: 'category'.tr,
                  icon: const Icon(Icons.dashboard_customize),
                ),
                BottomNavigationBarItem(
                  label: 'search'.tr,
                  icon: const Icon(Icons.search),
                ),
                BottomNavigationBarItem(
                  label: 'settings'.tr,
                  icon: const Icon(Icons.settings),
                ),
              ],
              unselectedItemColor: unselectedColor,
              selectedLabelStyle: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
              selectedItemColor: Colors.red,
              selectedFontSize: 12,
              unselectedFontSize: 12,
              iconSize: 28,
            ),
          ),
        ),
      ),
    );
  }
}
