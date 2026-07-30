import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

class WeatherAnimation extends StatelessWidget {
  final int condition; // OpenWeatherMap condition code
  const WeatherAnimation({super.key, required this.condition});

  String _assetFor(int id) {
    if (id >= 200 && id < 300) return 'assets/lottie/thunder.json'; // Thunderstorms
    if (id >= 300 && id < 600) return 'assets/lottie/rain.json';    // Drizzle + Rain
    if (id == 800) return 'assets/lottie/sunny.json';               // Clear sky
    if (id > 800) return 'assets/lottie/cloudy.json';               // Clouds
    return 'assets/lottie/cloudy.json';                             // Default
  }

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      _assetFor(condition),
      height: 160,
      fit: BoxFit.contain,
    );
  }
}
