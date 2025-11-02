import 'forecast_day.dart';

class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final int humidity;
  final double windSpeed;
  final String icon;
  final int visibility;
  final double feelsLike;
  final int pressure;
  final List<ForecastDay> forecast;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
    required this.visibility,
    required this.feelsLike,
    required this.pressure,
    required this.forecast,
  });

  Weather copyWith({
    List<ForecastDay>? forecast,
  }) {
    return Weather(
      cityName: cityName,
      temperature: temperature,
      description: description,
      humidity: humidity,
      windSpeed: windSpeed,
      icon: icon,
      visibility: visibility,
      feelsLike: feelsLike,
      pressure: pressure,
      forecast: forecast ?? this.forecast,
    );
  }

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['city_name']?.toString() ?? 'Inconnu',
      temperature: _toDouble(json['temperature']),
      description: json['description']?.toString() ?? '',
      humidity: _toInt(json['humidity']),
      windSpeed: _toDouble(json['wind_speed']),
      icon: json['icon']?.toString() ?? '01d',
      visibility: _toInt(json['visibility']),
      feelsLike: _toDouble(json['feels_like']),
      pressure: _toInt(json['pressure']),
      // Gestion du cas où 'forecast' est null
      forecast: (json['forecast'] as List? ?? [])
          .map((item) => ForecastDay.fromJson(item))
          .toList(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}