import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:horizon_weather1/core/models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _key = '1073b552be463a8da581b4f303f3cd35';

  Future<Weather> getWeather(String city) async {
    final uri = Uri.parse('$_baseUrl/weather?q=$city&units=metric&appid=$_key');
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      return Weather.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('Error fetching weather');
    }
  }

  Future<List<Weather>> getForecast(String city) async {
    final uri = Uri.parse(
      '$_baseUrl/forecast?q=$city&units=metric&appid=$_key',
    );
    final res = await http.get(uri);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List list = data['list'];

      List<Weather> daily = [];
      final Set<int> addedDays = {}; //

      for (var item in list) {
        final w = Weather.fromJson({'name': data['city']['name'], ...item});

        if (!addedDays.contains(w.date.day)) {
          addedDays.add(w.date.day);
          daily.add(w);
        }

        if (daily.length >= 5) break;
      }

      return daily;
    } else {
      throw Exception('Error fetching forecast');
    }
  }
}
