import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/weather_provider.dart';
import '../models/weather_model.dart';

class CitiesScreen extends StatefulWidget {
  final VoidCallback? onSwitchToHome;

  const CitiesScreen({super.key, this.onSwitchToHome});

  @override
  State<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends State<CitiesScreen> {
  String query = '';
  final controller = TextEditingController();

  List<String> _pinFirst(List<String> items, List<String> pinnedCities) {
    final sorted = items.toList()..sort();
    final pinned = pinnedCities.where(sorted.contains).toList();
    for (final p in pinned) {
      sorted.remove(p);
    }
    return [...pinned, ...sorted];
  }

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
      default:
        return const LinearGradient(
          colors: [Colors.lightBlueAccent, Colors.blue],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
    }
  }

  Future<void> _useMyLocation(BuildContext context) async {
    final wp = context.read<WeatherProvider>();

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location services are disabled')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permanently denied')),
      );
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition();
      await wp.useCurrentLocation(position.latitude, position.longitude);

      if (mounted && wp.current != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Weather updated: ${wp.current!.city}')),
        );
        widget.onSwitchToHome?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WeatherProvider>();
    final results = _pinFirst(wp.search(query), wp.pinnedCities);

    final current = wp.current;
    final bg = current != null
        ? _backgroundGradient(current.main)
        : const LinearGradient(
            colors: [Colors.blueGrey, Colors.black87],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );

    final popularCities = ["Accra", "Kumasi", "Cape Coast", "Tamale", "Takoradi"];
    final nearbyCities = ["Kasoa", "Tema", "Madina", "Ashaiman"];
    final allCities = _pinFirst(wp.allCities, wp.pinnedCities);

    return Container(
      decoration: BoxDecoration(gradient: bg),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Search Cities'),
          backgroundColor: Colors.transparent,
          actions: [
            IconButton(
              icon: const Icon(Icons.my_location),
              tooltip: "Use my location",
              onPressed: () => _useMyLocation(context),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'Search for a city...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => query = v),
              ),
            ),
            Expanded(
              child: query.isNotEmpty
                  ? results.isEmpty
                      ? const Center(
                          child: Text(
                            "City not available in this app",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : _buildCityGrid(results, wp)
                  : ListView(
                      children: [
                        if (wp.recentCities.isNotEmpty)
                          _buildSection(
                            "Recent Searches",
                            wp.recentCities.reversed.toList(),
                            wp,
                            icon: Icons.history,
                          ),
                        if (wp.pinnedCities.isNotEmpty)
                          _buildSection(
                            "Favorites",
                            wp.pinnedCities,
                            wp,
                            icon: Icons.star,
                          ),
                        _buildSection("Popular Cities", popularCities, wp, icon: Icons.public),
                        _buildSection("Nearby Cities", nearbyCities, wp, icon: Icons.location_on),
                        _buildSection("All Cities", allCities, wp, icon: Icons.list),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> cities, WeatherProvider wp,
      {IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              if (icon != null)
                Icon(icon, size: 18, color: Colors.white, shadows: [
                  const Shadow(color: Colors.black, blurRadius: 3)
                ]),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                ),
              ),
            ],
          ),
        ),
        _buildCityGrid(cities, wp),
      ],
    );
  }

  Widget _buildCityGrid(List<String> cities, WeatherProvider wp) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cities.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemBuilder: (context, i) {
        final city = cities[i];
        return FutureBuilder<WeatherModel?>(
          future: wp.getWeatherForCity(city),
          builder: (context, snapshot) {
            final isPinned = wp.isPinned(city);

            if (snapshot.connectionState == ConnectionState.waiting) {
              return _glassCard(
                child: const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
              );
            }

            if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
              return _glassCard(
                child: const Center(
                  child: Text(
                    "Error",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              );
            }

            final w = snapshot.data!;
            return GestureDetector(
              onTap: () async {
                await wp.selectCity(city);
                wp.addRecentCity(city);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Current city set to $city')),
                  );
                  widget.onSwitchToHome?.call();
                }
              },
              child: _glassCard(
                glow: isPinned,
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.network(
                            'https://openweathermap.org/img/wn/${w.iconCode}@2x.png',
                            height: 54,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            city,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${w.tempC.toStringAsFixed(0)}°  ${w.main}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: InkWell(
                        onTap: () => wp.togglePinnedCity(city),
                        child: Icon(
                          isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                          color: isPinned ? Colors.amber : Colors.white70,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _glassCard({required Widget child, bool glow = false}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24, width: 1.2),
            boxShadow: glow
                ? [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.4),
                      blurRadius: 12,
                      spreadRadius: 1,
                    )
                  ]
                : [],
          ),
          child: child,
        ),
      ),
    );
  }
}
