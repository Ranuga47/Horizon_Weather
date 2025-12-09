import 'package:flutter/material.dart';
import 'package:horizon_weather1/core/services/database_helper.dart';
import 'package:horizon_weather1/core/models/city_model.dart';

class CityProvider with ChangeNotifier {
  List<City> _savedCities = [];
  bool _isLoading = false;

  List<City> get savedCities => _savedCities;
  bool get isLoading => _isLoading;

  Future<void> loadCities() async {
    _isLoading = true;
    notifyListeners();

    _savedCities = await DatabaseHelper.instance.getCities();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCity(String name, String nickname) async {
    final city = City(name: name, nickname: nickname);
    await DatabaseHelper.instance.insertCity(city);
    await loadCities();
  }

  Future<void> updateNickname(int id, String newNick) async {
    await DatabaseHelper.instance.updateCityNickname(id, newNick);
    await loadCities();
  }

  Future<void> removeCity(int id) async {
    await DatabaseHelper.instance.deleteCity(id);
    await loadCities();
  }
}
