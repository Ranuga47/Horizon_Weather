import 'package:flutter/material.dart';

class SettingsProvider with ChangeNotifier {
  bool _useCelsius = true;
  bool _notificationsEnabled = true;

  bool get useCelsius => _useCelsius;
  bool get notificationsEnabled => _notificationsEnabled;

  void toggleUnit(bool value) {
    _useCelsius = value;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }
}
