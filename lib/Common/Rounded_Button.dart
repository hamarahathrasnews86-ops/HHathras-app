import 'package:flutter/material.dart';

import 'Bold_Text.dart';

class RoundedButton extends StatefulWidget {
  final String title;
  final Widget? widget;
  final double fontsize;
  final double radius;
  final double? leftWidth;
  final VoidCallback onTap;
  final Color buttonColor;
  final Color textColor;
  final Color borderColor;
  final Color iconColor;
  final IconData? iconsDataLeft;
  final IconData? iconsDataRight;

  const RoundedButton({
    Key? key,
    required this.title,
    required this.onTap,
    this.buttonColor = const Color(0xFF0F7BDF),
    this.textColor = Colors.white,
    this.iconColor = Colors.black,
    this.borderColor = Colors.white,
    this.iconsDataLeft,
    this.iconsDataRight,
    this.radius = 10,
    this.fontsize = 16,
    this.leftWidth,
    this.widget,
  }) : super(key: key);

  @override
  _RoundedButtonState createState() => _RoundedButtonState();
}

class _RoundedButtonState extends State<RoundedButton> {


  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
      },
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(width: 0, color: widget.borderColor),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              widget.widget ?? SizedBox.shrink(),
              if (widget.iconsDataLeft != null)
                Icon(
                  widget.iconsDataLeft,
                  color: widget.iconColor,
                ),
              if (widget.iconsDataLeft != null)
                SizedBox(width: widget.leftWidth ?? 8),
              BoldText(
                name: widget.title,
                fontsize: widget.fontsize,
                color: widget.textColor,
              ),
              if (widget.iconsDataRight != null)
                Icon(
                  widget.iconsDataRight,
                  color: widget.iconColor,
                ),
            ],
          ),
        ),
      ),
    );
  }
}