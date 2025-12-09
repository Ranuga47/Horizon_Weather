class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final String iconCode;
  final double windSpeed;
  final int humidity;
  final DateTime date;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.windSpeed,
    required this.humidity,
    required this.date,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is int) return val.toDouble();
      return val as double;
    }

    return Weather(
      cityName: json['name'] ?? '',
      temperature: toDouble(json['main']['temp']),
      description: (json['weather'] != null && json['weather'].isNotEmpty)
          ? json['weather'][0]['description']
          : '',
      iconCode: (json['weather'] != null && json['weather'].isNotEmpty)
          ? json['weather'][0]['icon']
          : '01d',
      windSpeed: toDouble(json['wind']['speed']),
      humidity: (json['main']['humidity'] as num?)?.toInt() ?? 0,

      date: DateTime.fromMillisecondsSinceEpoch((json['dt'] as int) * 1000),
    );
  }
}
