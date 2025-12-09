import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:horizon_weather1/core/theme/app_theme.dart';
import 'package:horizon_weather1/features/home/logic/weather_provider.dart';
import 'package:horizon_weather1/features/favorites/logic/city_provider.dart';
import 'package:horizon_weather1/features/settings/logic/settings_provider.dart';
import 'package:horizon_weather1/features/home/presentation/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => CityProvider()..loadCities()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const WeatherHorizonApp(),
    ),
  );
}

class WeatherHorizonApp extends StatelessWidget {
  const WeatherHorizonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather Horizon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
