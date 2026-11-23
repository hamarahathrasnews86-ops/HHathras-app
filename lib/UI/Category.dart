import 'package:flutter/material.dart';
import 'MyCat.dart';

/// Legacy route kept for existing navigation; category data now comes from WP.
class Categorypage extends StatelessWidget {
  const Categorypage({super.key});

  @override
  Widget build(BuildContext context) => const MyCat();
}
