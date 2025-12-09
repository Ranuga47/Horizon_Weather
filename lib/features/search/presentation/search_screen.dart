import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:horizon_weather1/features/home/logic/weather_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // Common cities for quick access
  static const List<String> _cityOptions = [
    'Colombo,LK',
    'Kandy,LK',
    'Galle,LK',
    'Jaffna,LK',
    'London,UK',
    'New York,US',
    'Tokyo,JP',
    'Paris,FR',
    'Sydney,AU',
    'Dubai,AE',
    'Singapore,SG',
    'Mumbai,IN',
    'Bangkok,TH',
    'Hokkaido,JP',
    'Toronto,CA',
    'Vancouver,CA',
    'Saint Cloud,MN',
  ];

  void _doSearch(String city) async {
    if (city.trim().isEmpty) return;

    FocusScope.of(context).unfocus();

    // trigger search
    await Provider.of<WeatherProvider>(
      context,
      listen: false,
    ).fetchWeather(city);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search City"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textVal) {
                if (textVal.text == '') return const Iterable<String>.empty();

                return _cityOptions.where((String option) {
                  return option.toLowerCase().contains(
                    textVal.text.toLowerCase(),
                  );
                });
              },
              onSelected: (String selection) => _doSearch(selection),

              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Enter city (e.g. Kandy)",
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (val) => _doSearch(val),
                );
              },

              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4.0,
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 48,
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final option = options.elementAt(index);
                          return ListTile(
                            leading: const Icon(
                              Icons.location_on_outlined,
                              size: 20,
                            ),
                            title: Text(option),
                            onTap: () => onSelected(option),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            const Text(
              "Popular Searches",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8.0,
              children: [
                _chip(context, "Colombo,LK"),
                _chip(context, "London"),
                _chip(context, "Tokyo"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, String label) {
    return ActionChip(
      label: Text(label),
      backgroundColor: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      onPressed: () => _doSearch(label),
    );
  }
}
