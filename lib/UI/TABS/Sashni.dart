import 'package:flutter/material.dart';

import 'category_feed.dart';

class Sashni extends StatelessWidget {
  const Sashni({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: CategoryNewsFeed(categoryId: 53));
}
