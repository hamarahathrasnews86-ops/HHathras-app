import 'package:flutter/material.dart';

import 'category_feed.dart';

class Countries extends StatelessWidget {
  const Countries({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: CategoryNewsFeed(categoryId: 49));
}
