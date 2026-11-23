import 'package:flutter/material.dart';

import 'category_feed.dart';

class Games extends StatelessWidget {
  const Games({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: CategoryNewsFeed(categoryId: 29));
}
