import "package:flutter/material.dart";

class BoldText2 extends StatelessWidget {
  const BoldText2({
    super.key,
    required this.name,
    required this.fontsize,
    this.fontWeight = FontWeight.w400,
    this.color,
    this.textAlign = TextAlign.start,
  });
  final String name;
  final double fontsize;
  final TextAlign textAlign;

  final FontWeight? fontWeight;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      textAlign: textAlign,
      style: TextStyle(
        fontSize: fontsize,
        fontWeight: fontWeight,
        color: color ?? Colors.white,
      ),
    );
  }
}
