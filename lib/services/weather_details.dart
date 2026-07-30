// lib/widgets/weather_details_grid.dart
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import 'package:intl/intl.dart';

class WeatherDetailsGrid extends StatelessWidget {
  final WeatherModel weather;

  const WeatherDetailsGrid({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3,
      children: [
        _buildTile(Icons.thermostat, 'Feels Like',
            '${weather.feelsLike.toStringAsFixed(1)}°C'),
        _buildTile(Icons.water_drop, 'Humidity', '${weather.humidity}%'),
        _buildTile(Icons.air, 'Wind', '${weather.windSpeed} m/s'),
        _buildTile(Icons.speed, 'Pressure', '${weather.pressure} hPa'),
        _buildTile(Icons.wb_sunny, 'Sunrise',
            DateFormat.Hm().format(weather.sunrise)),
        _buildTile(Icons.nightlight_round, 'Sunset',
            DateFormat.Hm().format(weather.sunset)),
      ],
    );
  }

  Widget _buildTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
