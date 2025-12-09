import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:horizon_weather1/features/favorites/logic/city_provider.dart';
import 'package:horizon_weather1/features/home/logic/weather_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CityProvider>(context);
    final cities = provider.savedCities;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cities"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: cities.isEmpty
          ? const Center(child: Text("No cities saved yet."))
          : ListView.builder(
              itemCount: cities.length,
              itemBuilder: (context, index) {
                final city = cities[index];

                return Dismissible(
                  key: Key(city.id.toString()),
                  background: Container(color: Colors.red),
                  onDismissed: (_) {
                    provider.removeCity(city.id!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${city.name} removed")),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Text(
                        city.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(city.nickname),
                      leading: const Icon(
                        Icons.location_city,
                        color: Colors.blueAccent,
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // load city and go to home
                        Provider.of<WeatherProvider>(
                          context,
                          listen: false,
                        ).fetchWeather(city.name);

                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, provider),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, CityProvider provider) {
    final nameCtrl = TextEditingController();
    final nickCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add City"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "City Name (e.g. Paris)",
              ),
            ),
            TextField(
              controller: nickCtrl,
              decoration: const InputDecoration(
                labelText: "Nickname (Optional)",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                final nick = nickCtrl.text.trim().isEmpty
                    ? 'My City'
                    : nickCtrl.text.trim();
                provider.addCity(nameCtrl.text.trim(), nick);
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
