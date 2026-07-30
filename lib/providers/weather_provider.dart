import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/all_cities.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherModel? current;
  String currentCity = 'Accra,GH'; //Use country code to be API-safe
  final List<String> allCities = List.from(AllCities.defaults);

  List<String> pinnedCities = [];
  List<String> favoriteCities = [];
  List<String> _recentCities = [];
  List<String> get recentCities => _recentCities;

  bool isLoading = false;
  final Map<String, WeatherModel> _cache = {};

  static const _pinnedKey = 'pinned_cities';
  static const _favoritesKey = 'favorite_cities';
  static const _lastCityKey = 'last_city';
  static const _recentKey = 'recent_cities';

  WeatherProvider();

  static Future<WeatherProvider> init() async {
    final w = WeatherProvider();
    final prefs = await SharedPreferences.getInstance();
    w.pinnedCities = prefs.getStringList(_pinnedKey) ?? [];
    w.favoriteCities = prefs.getStringList(_favoritesKey) ?? [];
    w.currentCity = prefs.getString(_lastCityKey) ?? 'Accra,GH';
    w._recentCities = prefs.getStringList(_recentKey) ?? [];
    await w.refresh();
    return w;
  }

  Future<void> refresh() async {
    try {
      isLoading = true;
      notifyListeners();

      final data = await WeatherService.fetchByCity(currentCity);
      if (data == null) {
        debugPrint("⚠ City not available: $currentCity");
        current = null;
        return;
      }

      current = data;
      _cache[currentCity] = current!;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastCityKey, currentCity);
    } catch (e) {
      debugPrint('Weather load error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectCity(String city) async {
    currentCity = city;
    final data = await WeatherService.fetchByCity(city);
    if (data == null) {
      debugPrint("⚠ City not available: $city");
      current = null;
      notifyListeners();
      return;
    }

    current = data;
    _cache[city] = data;
    await addRecentCity(city);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCityKey, city);
    notifyListeners();
  }

  Future<void> togglePinnedCity(String city) async {
    if (pinnedCities.contains(city)) {
      pinnedCities.remove(city);
    } else {
      pinnedCities.add(city);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_pinnedKey, pinnedCities);
    notifyListeners();
  }

  bool isPinned(String city) => pinnedCities.contains(city);

  Future<void> toggleFavoriteCity(String city) async {
    if (favoriteCities.contains(city)) {
      favoriteCities.remove(city);
    } else {
      favoriteCities.add(city);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, favoriteCities);
    notifyListeners();
  }

  bool isFavorite(String city) => favoriteCities.contains(city);

  List<String> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return allCities;

    //Search only by city name, ignore country code
    return allCities.where((c) {
      final name = c.split(',').first.toLowerCase();
      return name.contains(q);
    }).toList();
  }

  Future<WeatherModel?> getWeatherForCity(String city) async {
    if (_cache.containsKey(city)) return _cache[city]!;
    final data = await WeatherService.fetchByCity(city);
    if (data != null) {
      _cache[city] = data;
    }
    return data;
  }

  Future<void> addRecentCity(String city) async {
    _recentCities.remove(city);
    _recentCities.add(city);
    if (_recentCities.length > 10) {
      _recentCities = _recentCities.sublist(_recentCities.length - 10);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentKey, _recentCities);
    notifyListeners();
  }

  Future<void> useCurrentLocation(double latitude, double longitude) async {
    try {
      isLoading = true;
      notifyListeners();

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied');
      }

      double lat = latitude;
      double lon = longitude;

      if (lat == 0.0 && lon == 0.0) {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
        ).timeout(const Duration(seconds: 10), onTimeout: () {
          throw Exception("Location request timed out");
        });
        lat = pos.latitude;
        lon = pos.longitude;
      }

      String detectedCity = 'Accra,GH'; //include fallback with code
      try {
        final placemarks = await geocoding.placemarkFromCoordinates(lat, lon);

        if (placemarks.isNotEmpty) {
          final pm = placemarks.first;

          final country = pm.isoCountryCode ?? '';
          final locality = pm.locality;
          final subAdmin = pm.subAdministrativeArea;
          final admin = pm.administrativeArea;

          final baseName = locality ?? subAdmin ?? admin ?? 'Accra';

          if (country.isNotEmpty) {
            detectedCity = "$baseName,$country";
          } else {
            detectedCity = baseName;
          }
        } else {
          debugPrint("⚠ No placemarks returned, fallback to Accra,GH");
        }
      } catch (e) {
        debugPrint('Reverse geocode failed safely: $e');
      }

      final model = await WeatherService.fetchByCoords(lat, lon);
      if (model == null) {
        debugPrint("⚠ Could not fetch weather for location");
        current = null;
        return;
      }

      current = model.copyWith(city: detectedCity);
      currentCity = detectedCity;
      _cache[currentCity] = current!;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastCityKey, currentCity);
    } catch (e) {
      debugPrint('Location weather load error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
