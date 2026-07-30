import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';

class CityListTile extends StatelessWidget {
  final String city; // stored as "City,CC"
  final bool pinned;
  final VoidCallback onTap;
  final VoidCallback onTogglePinned;

  const CityListTile({
    super.key,
    required this.city,
    required this.pinned,
    required this.onTap,
    required this.onTogglePinned,
  });

  LinearGradient _gradientFor(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return const LinearGradient(
          colors: [Colors.orangeAccent, Colors.yellow],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'clouds':
        return const LinearGradient(
          colors: [Colors.blueGrey, Colors.grey],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'rain':
        return const LinearGradient(
          colors: [Colors.indigo, Colors.blueGrey],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'thunderstorm':
        return const LinearGradient(
          colors: [Colors.deepPurple, Colors.black87],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return const LinearGradient(
          colors: [Colors.lightBlueAccent, Colors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WeatherProvider>();

    return FutureBuilder<WeatherModel?>(
      future: wp.getWeatherForCity(city), // use full "City,CC"
      builder: (context, snapshot) {
        final w = snapshot.data;

        // Extract "City" part for display
        final displayName = city.contains(',')
            ? city.split(',').first
            : city;

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: w != null
                  ? _gradientFor(w.main)
                  : const LinearGradient(
                      colors: [Colors.blueGrey, Colors.black26],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 6,
                  offset: const Offset(2, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 📍 City + Pin
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          displayName, // 
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          pinned ? Icons.push_pin : Icons.push_pin_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: onTogglePinned,
                      )
                    ],
                  ),
                  const Spacer(),

                  // 🌡 Weather details
                  if (w != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.network(
                          w.iconUrl,
                          width: 32,
                          height: 32,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${w.tempC.toStringAsFixed(0)}°C',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            w.smartDescription,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  else
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
