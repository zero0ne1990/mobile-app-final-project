import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class Weather {
  final double maxTemperature;
  final bool usedDefaultLocation;

  Weather({required this.maxTemperature, required this.usedDefaultLocation});
}

class WeatherService {
  // Returns null if the phone cannot or may not give its location.
  Future<Position?> _getPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (error) {
      return null;
    }
  }

  // Gets today's highest temperature from the Open-Meteo API.
  Future<Weather> getTodayWeather() async {
    // Do not wait forever if the permission question is not answered.
    final position = await _getPosition()
        .timeout(const Duration(seconds: 15), onTimeout: () => null);

    // Baghdad is used when there is no location.
    final latitude = position?.latitude ?? 33.31;
    final longitude = position?.longitude ?? 44.36;

    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude&longitude=$longitude'
      '&daily=temperature_2m_max&forecast_days=1&timezone=auto',
    );

    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Weather error ${response.statusCode}');
    }

    // JSON text -> Dart Map
    final Map<String, dynamic> data = jsonDecode(response.body);
    final num temperature = data['daily']['temperature_2m_max'][0];

    return Weather(
      maxTemperature: temperature.toDouble(),
      usedDefaultLocation: position == null,
    );
  }
}
