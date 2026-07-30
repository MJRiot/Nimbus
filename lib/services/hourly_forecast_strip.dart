// lib/widgets/hourly_forecast_strip.dart
import 'package:flutter/material.dart';

class HourlyForecastStrip extends StatelessWidget {
  final String city;
  const HourlyForecastStrip({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    //Placeholder: Replace with real forecast data later
    final List<Map<String, dynamic>> mockHours = [
      {'time': '10 AM', 'temp': '29°', 'icon': Icons.wb_sunny},
      {'time': '1 PM', 'temp': '27°', 'icon': Icons.cloud},
      {'time': '4 PM', 'temp': '26°', 'icon': Icons.grain},
      {'time': '7 PM', 'temp': '24°', 'icon': Icons.nightlight_round},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hourly Forecast',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: mockHours.length,
            itemBuilder: (context, i) {
              final h = mockHours[i];
              return Container(
                width: 80,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(h['icon'] as IconData, size: 28),
                    const SizedBox(height: 4),
                    Text(h['time'] as String,
                        style: const TextStyle(fontSize: 12)),
                    Text(h['temp'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
