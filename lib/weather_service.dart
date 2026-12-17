import 'dart:convert';
import 'package:http/http.dart' as http;
import 'weather_data.dart';

class WeatherService {
  Future<WeatherData> getWeather(String city) async {

    // A. Get city coordinates
    final geoUri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': city,
        'count': '1',
        'language': 'en',
        'format': 'json',
      },
    );

    final geoResponse = await http.get(geoUri);

    if (geoResponse.statusCode != 200) {
      throw Exception('Could not find the location. Try again.');
    }

    final geoData = jsonDecode(geoResponse.body);
    final results = geoData['results'];

    if (results == null || results.isEmpty) {
      throw Exception('City not found. Check the spelling.');
    }

    final location = results[0];
    final latitude = location['latitude'];
    final longitude = location['longitude'];
    final cityName = location['name'].toString();

    // B. Get current weather
    final weatherUri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'weather_code,wind_speed_10m',
        'temperature_unit': 'celsius',
        'wind_speed_unit': 'kmh',
        'timezone': 'auto',
      },
    );

    final weatherResponse = await http.get(weatherUri);

    if (weatherResponse.statusCode != 200) {
      throw Exception('Weather service is not responding.');
    }

    final weatherJson = jsonDecode(weatherResponse.body);

    return WeatherData.fromJson(cityName, weatherJson);
  }
}
