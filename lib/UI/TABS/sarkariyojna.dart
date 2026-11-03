import 'package:flutter/material.dart';

class Sarkariyojna extends StatefulWidget {
  const Sarkariyojna({super.key});

  @override
  State<Sarkariyojna> createState() => _SarkariyojnaState();
}

class _SarkariyojnaState extends State<Sarkariyojna> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          child: Center(
            child: Text('No Item Found!'),
            // child: CircularProgressIndicator( color:  Colors.red),
          ),
        ),
      ],
    );
  }
}
