# Nimbus GH

A Flutter weather app designed for Ghana. Features:
- Home and Cities tabs 
- Dark/Light theme toggle
- Lottie animations per weather type
- Real-time weather via OpenWeatherMap
- Favorite (pin) cities and show them first

## Setup
1. Get an API key from https://openweathermap.org/api
2. Put it in `lib/services/weather_service.dart` where `YOUR_OPENWEATHER_API_KEY_HERE` is.
3. Replace the placeholder Lottie files in `assets/lottie/` with real animations (optional but recommended).
4. Run:
```
flutter pub get
flutter run
```
