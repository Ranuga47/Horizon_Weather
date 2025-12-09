import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:horizon_weather1/features/settings/logic/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Preferences",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            SwitchListTile(
              title: const Text("Use Celsius (°C)"),
              subtitle: const Text("Toggle off for Fahrenheit (°F)"),
              value: settings.useCelsius,
              onChanged: (val) => settings.toggleUnit(val),
            ),

            SwitchListTile(
              title: const Text("Severe Weather Alerts"),
              subtitle: const Text(
                "Get notified about cautious weather conditions",
              ),
              value: settings.notificationsEnabled,
              onChanged: (val) => settings.toggleNotifications(val),
            ),

            const Divider(height: 40),

            const Text(
              "About",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text("Horizon Weather v1.0"),
                subtitle: Text("Developer: Ranuga Wijethunga"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
