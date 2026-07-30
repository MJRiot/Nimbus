import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_animation.dart';
import '../services/hourly_forecast_strip.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  LinearGradient _backgroundGradient(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return const LinearGradient(
          colors: [Colors.orangeAccent, Colors.yellow],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'clouds':
        return const LinearGradient(
          colors: [Colors.blueGrey, Colors.grey],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'rain':
        return const LinearGradient(
          colors: [Colors.indigo, Colors.blueGrey],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'thunderstorm':
        return const LinearGradient(
          colors: [Colors.deepPurple, Colors.black87],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case 'snow':
        return const LinearGradient(
          colors: [Colors.lightBlueAccent, Colors.white70],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      default:
        return const LinearGradient(
          colors: [Colors.lightBlueAccent, Colors.blue],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
    }
  }

  String _advisoryMessage(String condition) {
    switch (condition.toLowerCase()) {
      case 'rain':
        return "🌧 With the current weather, take an umbrella and be prepared for rain.";
      case 'thunderstorm':
        return "⛈ Stormy weather today, better to stay indoors and stay safe.";
      case 'clear':
        return "☀ A beautiful day! Enjoy it and live to the fullest.";
      case 'clouds':
        return "☁ Cloudy skies today, but still a good time to step outside.";
      case 'snow':
        return "❄ Cold and snowy today — keep warm and stay safe.";
      default:
        return "ℹ Stay safe and make the most of your day!";
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final wp = context.watch<WeatherProvider>();
    final w = wp.current;

    return Stack(
      children: [
        // 🔹 Background Gradient
        AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          decoration: BoxDecoration(
            gradient: w != null
                ? _backgroundGradient(w.main)
                : const LinearGradient(
                    colors: [Colors.blueGrey, Colors.black87],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
          ),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                title: const Text('NIMBUS',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                actions: [
                  IconButton(
                    tooltip: 'Toggle theme',
                    onPressed: theme.toggle,
                    icon: Icon(
                      Theme.of(context).brightness == Brightness.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    onPressed: wp.refresh,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),

              // 🌡 Main Weather Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: w == null || wp.isLoading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(60.0),
                            child: CircularProgressIndicator(color: Colors.white),
                          ),
                        )
                      : Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(32),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(32),
                                    border: Border.all(
                                        color: Colors.white24, width: 1.2),
                                  ),
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      WeatherAnimation(condition: w.condition),
                                      const SizedBox(height: 12),
                                      Text(
                                        '${w.tempC.toStringAsFixed(0)}°',
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge
                                            ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        toBeginningOfSentenceCase(
                                                w.description) ??
                                            w.description,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(color: Colors.white70),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        w.city,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(color: Colors.white70),
                                      ),
                                      const SizedBox(height: 30),

                                      // 🌡 Inline stats
                                      Wrap(
                                        spacing: 32,
                                        runSpacing: 16,
                                        alignment: WrapAlignment.center,
                                        children: [
                                          _stat(Icons.thermostat, "Feels Like",
                                              "${w.feelsLike}°C"),
                                          _stat(Icons.air, "Wind",
                                              "${w.windSpeed} m/s"),
                                          _stat(Icons.water_drop, "Humidity",
                                              "${w.humidity}%"),
                                          _stat(Icons.speed, "Pressure",
                                              "${w.pressure} hPa"),
                                        ],
                                      ),

                                      const SizedBox(height: 30),
                                      HourlyForecastStrip(city: w.city),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // 🌟 Advisory Message Card
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: _backgroundGradient(w.main),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _advisoryMessage(w.main),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black38,
                                        blurRadius: 4,
                                        offset: Offset(1, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),

        // 🔹 Footer Fade Overlay (fix for blending)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.white),
        Text(label, style: const TextStyle(color: Colors.white70)),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
