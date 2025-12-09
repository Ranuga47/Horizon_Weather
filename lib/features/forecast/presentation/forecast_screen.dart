import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:horizon_weather1/features/home/logic/weather_provider.dart';
import 'package:horizon_weather1/core/models/weather_model.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);
    final forecast = provider.forecast;
    final city = provider.currentWeather?.cityName ?? "City";

    return Scaffold(
      appBar: AppBar(
        title: Text("$city 5-Day Trend"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: forecast.isEmpty
          ? const Center(child: Text("No forecast data available"))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    "Temperature Trend",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    height: 250,
                    child: LineChart(_buildChart(context, forecast)),
                  ),

                  const SizedBox(height: 30),

                  Expanded(
                    child: ListView.builder(
                      itemCount: forecast.length,
                      itemBuilder: (context, index) {
                        final item = forecast[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('E').format(item.date),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  DateFormat('d/M').format(item.date),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            title: Text(item.description),
                            trailing: Text(
                              "${item.temperature.toStringAsFixed(1)}°",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  LineChartData _buildChart(BuildContext context, List<Weather> data) {
    if (data.isEmpty) return LineChartData();

    // calculate dynamic Y-axis range
    double minTemp = data.map((e) => e.temperature).reduce(min);
    double maxTemp = data.map((e) => e.temperature).reduce(max);

    // round to nearest 5 for cleaner grid lines
    double minY = (minTemp / 5).floor() * 5.0;
    double maxY = (maxTemp / 5).ceil() * 5.0;

    // ensuring graph isn't flat
    if (maxY - minY < 10) {
      maxY = minY + 10;
    }

    return LineChartData(
      minY: minY,
      maxY: maxY,
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: 5,
            getTitlesWidget: (value, meta) {
              if (value % 5 == 0) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, meta) {
              int index = value.toInt();
              if (index >= 0 && index < data.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    DateFormat('E').format(data[index].date),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: data.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), e.value.temperature);
          }).toList(),
          isCurved: true,
          color: Theme.of(context).colorScheme.primary,
          barWidth: 4,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }
}
