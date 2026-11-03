
import 'package:flutter/material.dart';
class Utils {
  static void fieldFocusChange(BuildContext context,
      FocusNode current,
      FocusNode nextFocus) {
    current.unfocus();
    FocusScope.of(context).requestFocus(nextFocus);
  }

  static snackBar (String message, BuildContext context){
    return ScaffoldMessenger
        .of(context).showSnackBar(
        SnackBar(
            backgroundColor:Colors.red,
            content: Text(message))
    );
  }
}
