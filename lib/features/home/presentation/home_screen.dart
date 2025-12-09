import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';

// feature imports
import 'package:horizon_weather1/features/home/logic/weather_provider.dart';
import 'package:horizon_weather1/features/settings/logic/settings_provider.dart';
import 'package:horizon_weather1/core/models/weather_model.dart';
import 'package:horizon_weather1/features/forecast/presentation/forecast_screen.dart';
import 'package:horizon_weather1/features/search/presentation/search_screen.dart';
import 'package:horizon_weather1/features/favorites/presentation/favorites_screen.dart';
import 'package:horizon_weather1/features/settings/presentation/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    // fetch initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(
        context,
        listen: false,
      ).fetchWeather('Colombo,LK');
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final surfaceColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_rounded),
            onPressed: () => _openForecast(context),
          ),
        ],
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, child) {
          // loading state
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // error state
          if (provider.errorMessage.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage),
                  TextButton(
                    onPressed: () {
                      provider.fetchWeather('Colombo,LK');
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final weather = provider.currentWeather;
          if (weather == null) return const Center(child: Text("No data."));

          // handle temp conversion
          double displayTemp = weather.temperature;
          if (!settings.useCelsius) {
            displayTemp = (displayTemp * 9 / 5) + 32;
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  Text(weather.cityName, style: theme.headlineMedium),
                  const SizedBox(height: 16),

                  // alerts
                  _buildAlertBanner(weather, settings.notificationsEnabled),
                  const SizedBox(height: 8),

                  SizedBox(
                    height: 200,
                    child: Lottie.asset(
                      _getAnimation(weather.description),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.cloud,
                          size: 100,
                          color: Colors.white54,
                        );
                      },
                    ),
                  ),

                  Text(
                    '${displayTemp.toStringAsFixed(0)}°',
                    style: theme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    weather.description.toUpperCase(),
                    style: theme.headlineSmall?.copyWith(
                      letterSpacing: 1.2,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // details card
                  Card(
                    elevation: 0,
                    color: surfaceColor.withValues(alpha: 0.5),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _detailItem(
                            theme,
                            Icons.air,
                            '${weather.windSpeed} km/h',
                            'Wind',
                          ),
                          _detailItem(
                            theme,
                            Icons.water_drop_outlined,
                            '${weather.humidity}%',
                            'Humidity',
                          ),
                          _detailItem(
                            theme,
                            Icons.wb_sunny_outlined,
                            'Low',
                            'UV Index',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () => _openForecast(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      foregroundColor: Theme.of(
                        context,
                      ).colorScheme.onPrimaryContainer,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text("See 5-Day Forecast"),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  Widget _buildAlertBanner(Weather weather, bool enabled) {
    if (!enabled) return const SizedBox.shrink();

    String d = weather.description.toLowerCase();
    // simple check for severe weather
    bool severe =
        d.contains('rain') ||
        d.contains('storm') ||
        d.contains('snow') ||
        d.contains('extreme');

    if (!severe) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
          const SizedBox(width: 8),
          Text(
            "Alert: ${weather.description}",
            style: const TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _openForecast(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForecastScreen()),
    );
  }

  Widget _detailItem(TextTheme theme, IconData icon, String val, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey[400]),
        const SizedBox(height: 8),
        Text(
          val,
          style: theme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: theme.bodySmall?.copyWith(color: Colors.grey[500])),
      ],
    );
  }

  String _getAnimation(String desc) {
    desc = desc.toLowerCase();
    if (desc.contains('rain')) return 'assets/animations/rain.json';
    if (desc.contains('cloud')) return 'assets/animations/cloudy.json';
    if (desc.contains('clear')) return 'assets/animations/sunny.json';
    if (desc.contains('snow')) return 'assets/animations/snow.json';
    return 'assets/animations/sunny.json';
  }
}
