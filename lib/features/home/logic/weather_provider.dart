import 'package:flutter/material.dart';
import 'package:horizon_weather1/core/services/weather_service.dart';
import 'package:horizon_weather1/core/models/weather_model.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _service = WeatherService();

  Weather? _currentWeather;
  List<Weather> _forecast = [];
  bool _isLoading = false;
  String _errorMessage = '';

  Weather? get currentWeather => _currentWeather;
  List<Weather> get forecast => _forecast;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchWeather(String city) async {
    _isLoading = true;
    _errorMessage = '';

    _forecast = [];
    notifyListeners();

    try {
      // fetch parallel data
      _currentWeather = await _service.getWeather(city);
      _forecast = await _service.getForecast(city);
    } catch (e) {
      _errorMessage = 'Could not fetch weather for $city';
      debugPrint(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
