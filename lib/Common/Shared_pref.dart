import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class StateControllerB extends ChangeNotifier {
  String? _selectedState;

  String? get selectedState => _selectedState;

  set selectedState(String? newState) {
    _selectedState = newState;
    notifyListeners();
  }
}
class StateControllerA extends ChangeNotifier {
  String? _selectedState;

  String? get selectedState => _selectedState;

  set selectedState(String? newState) {
    _selectedState = newState;
    notifyListeners();
  }
}
