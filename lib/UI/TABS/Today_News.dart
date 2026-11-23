import 'package:flutter/material.dart';

import 'category_feed.dart';

class Todays_News extends StatelessWidget {
  const Todays_News({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: CategoryNewsFeed(categoryId: 48));
}
