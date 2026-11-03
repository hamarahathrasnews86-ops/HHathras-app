import 'package:flutter/material.dart';

class FontSizeNotifier with ChangeNotifier {
  double _fontSize = 16.0; // Default font size

  double get fontSize => _fontSize;

  void setFontSize(double newSize) {
    if (_fontSize != newSize) {
      _fontSize = newSize;
      notifyListeners();
    }
  }
}
