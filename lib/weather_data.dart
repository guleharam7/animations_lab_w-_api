class WeatherData {
  final String city;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int weatherCode;

  WeatherData({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
  });

  factory WeatherData.fromJson(
      String city, Map<String, dynamic> json) {
    final current = json['current'];

    return WeatherData(
      city: city,
      temperature:
          (current['temperature_2m'] as num).toDouble(),
      feelsLike:
          (current['apparent_temperature'] as num).toDouble(),
      humidity:
          (current['relative_humidity_2m'] as num).toInt(),
      windSpeed:
          (current['wind_speed_10m'] as num).toDouble(),
      weatherCode:
          (current['weather_code'] as num).toInt(),
    );
  }
}
