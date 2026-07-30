import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import 'providers/theme_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/home_screen.dart';
import 'screens/cities_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeProvider = await ThemeProvider.init();
  final weatherProvider = await WeatherProvider.init();

  // Try using current location on startup
  await _initLocation(weatherProvider);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => themeProvider),
        ChangeNotifierProvider(create: (_) => weatherProvider),
      ],
      child: const NimbusApp(),
    ),
  );
}

Future<void> _initLocation(WeatherProvider wp) async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return;

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever ||
      permission == LocationPermission.denied) {
    return;
  }

  final pos = await Geolocator.getCurrentPosition();
  await wp.useCurrentLocation(pos.latitude, pos.longitude);
}

class NimbusApp extends StatefulWidget {
  const NimbusApp({super.key});

  @override
  State<NimbusApp> createState() => _NimbusAppState();
}

class _NimbusAppState extends State<NimbusApp> {
  int _index = 0; // 0 = Home, 1 = Cities

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    final pages = [
      const HomeScreen(),
      CitiesScreen(onSwitchToHome: () => setState(() => _index = 0)), 
    ];

    return MaterialApp(
      title: 'Nimbus GH',
      themeMode: theme.mode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: pages[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.cloud_outlined),
              selectedIcon: Icon(Icons.cloud),
              label: 'Weather',
            ),
            NavigationDestination(
              icon: Icon(Icons.location_city_outlined),
              selectedIcon: Icon(Icons.location_city),
              label: 'Cities',
            ),
          ],
        ),
      ),
    );
  }
}
