import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const _apiKey = '82373081bdd5aea117b3f348d2322715';
  static const _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  //Normalize Ghana city names
  static String _normalizeCityName(String raw) {
    final map = {
      "Dome": "Sunyani",
      "Madina": "Sunyani",
      "Tema": "Sunyani",
      "Accra Metropolitan": "Accra",
    };
    return map[raw] ?? raw;
  }

  //Fetch raw JSON from OpenWeatherMap (by city name + country code)
  Future<Map<String, dynamic>?> fetchWeather(String cityWithCountry) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?q=$cityWithCountry&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["cod"].toString() != "200") {
          return null;
        }
        return data;
      } else {
        return null;
      }
    } catch (e) {
      if (e.toString().contains('ProgressEvent')) {
        throw Exception("Network error: Could not reach weather service");
      }
      rethrow;
    }
  }

  //Returns a WeatherModel? safely by city
  static Future<WeatherModel?> fetchByCity(String cityWithCountry) async {
    final service = WeatherService();
    final data = await service.fetchWeather(cityWithCountry);
    if (data == null) return null;

    //Ensure "name" is never empty
    data['name'] = (data['name'] != null &&
            data['name'].toString().trim().isNotEmpty)
        ? data['name']
        : cityWithCountry.split(',').first;

    //Only normalize Ghana names
    if (cityWithCountry.toLowerCase().endsWith(',gh')) {
      data['name'] = _normalizeCityName(data['name']);
    }

    return WeatherModel.fromJson(data);
  }

  //Fetch by GPS coordinates
  static Future<WeatherModel?> fetchByCoords(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["cod"].toString() != "200") {
          return null;
        }

        String cityName =
            (data['name'] != null && data['name'].toString().trim().isNotEmpty)
                ? data['name']
                : "Current Location";

        // Only normalize Ghana names
        data['name'] = _normalizeCityName(cityName);
        return WeatherModel.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      if (e.toString().contains('ProgressEvent')) {
        throw Exception("Network error: Could not reach weather service");
      }
      rethrow;
    }
  }
}
