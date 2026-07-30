class WeatherModel {
  final String city;
  final double tempC;
  final String description; // e.g., "light rain"
  final String main;        // e.g., "Rain", "Clouds"
  final int condition;      // weather condition code
  final int humidity;       // %
  final double windSpeed;   // m/s
  final double feelsLike;   // "feels like" temperature
  final int pressure;       // hPa
  final DateTime sunrise;
  final DateTime sunset;

  //  Exact icon code from API (e.g. "10d")
  final String iconCode;

  WeatherModel({
    required this.city,
    required this.tempC,
    required this.description,
    required this.main,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.feelsLike,
    required this.pressure,
    required this.sunrise,
    required this.sunset,
    required this.iconCode,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final weather = (json['weather'] != null && json['weather'].isNotEmpty)
        ? json['weather'][0]
        : {};

    return WeatherModel(
      city: json['name'] ?? 'Unknown',
      tempC: (json['main']?['temp'] ?? 0).toDouble(),
      description: weather['description'] ?? 'N/A',
      main: weather['main'] ?? 'N/A',
      condition: weather['id'] ?? 0,
      humidity: json['main']?['humidity'] ?? 0,
      windSpeed: (json['wind']?['speed'] ?? 0).toDouble(),
      feelsLike: (json['main']?['feels_like'] ?? 0).toDouble(),
      pressure: json['main']?['pressure'] ?? 0,
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        ((json['sys']?['sunrise'] ?? 0) as int) * 1000,
        isUtc: true,
      ).toLocal(),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        ((json['sys']?['sunset'] ?? 0) as int) * 1000,
        isUtc: true,
      ).toLocal(),
      iconCode: weather['icon'] ?? '01d', // fallback to sunny day
    );
  }

  /// Always correct URL from OpenWeather
  String get iconUrl => "https://openweathermap.org/img/wn/$iconCode@2x.png";

  /// Smarter classification instead of raw description
  String get smartDescription {
    if (condition >= 200 && condition < 300) {
      return "Thunderstorm";
    } else if (condition >= 300 && condition < 400) {
      return "Drizzle";
    } else if (condition >= 500 && condition < 600) {
      return "Rain";
    } else if (condition >= 600 && condition < 700) {
      return "Snow";
    } else if (condition == 800) {
      return "Clear Sky";
    } else if (condition > 800) {
      return "Cloudy";
    }
    return main;
  }

  //Allow copying with a new city name (for reverse geocoding)
  WeatherModel copyWith({String? city}) {
    return WeatherModel(
      city: city ?? this.city,
      tempC: tempC,
      description: description,
      main: main,
      condition: condition,
      humidity: humidity,
      windSpeed: windSpeed,
      feelsLike: feelsLike,
      pressure: pressure,
      sunrise: sunrise,
      sunset: sunset,
      iconCode: iconCode,
    );
  }
}
