import 'dart:convert';
import 'package:http/http.dart' as http;
import 'location_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:ma_meteo/models/weather.dart';
import 'package:ma_meteo/models/city.dart';
import 'package:ma_meteo/models/forecast_day.dart';

class ApiService {
  final String baseUrl;

  ApiService() : baseUrl = "http://10.0.2.2:8001" {
    print('API Base URL: $baseUrl');
  }

  Future<Weather> fetchWeather(double lat, double lon) async {
    final url = Uri.parse('$baseUrl/api/weather')
        .replace(queryParameters: {
      'lat': lat.toString(),
      'lon': lon.toString(),
    });

    return _fetchWeather(url);
  }

  Future<Weather> fetchWeatherForCity(String cityName, String countryCode) async {
    final coords = await getCityCoordinates(cityName, countryCode);

    final url = Uri.parse('$baseUrl/api/weather')
        .replace(queryParameters: {
      'lat': coords.latitude.toString(),
      'lon': coords.longitude.toString(),
    });

    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      // CORRECTION : Vérification améliorée du format de réponse
      if (response.statusCode == 200) {
        try {
          return Weather.fromJson(json.decode(response.body));
        } catch (e) {
          throw 'Format de réponse invalide: ${e.toString()}';
        }
      }
      else if (response.statusCode == 401) {
        throw 'Session expirée. Veuillez vous reconnecter.';
      }
      else if (response.statusCode == 403) {
        throw 'Météo non disponible pour cette ville';
      }
      else {
        // CORRECTION : Gestion sécurisée des erreurs serveur
        try {
          final errorData = json.decode(response.body);
          throw errorData['message'] ?? 'Erreur serveur (${response.statusCode})';
        } catch (e) {
          throw 'Erreur serveur (${response.statusCode}) - ${response.body}';
        }
      }
    } catch (e) {
      print('Error fetching city weather: $e');
      rethrow;
    }
  }

  Future<LatLng> getCityCoordinates(String cityName, String countryCode) async {
    try {
      final url = Uri.parse('$baseUrl/api/geocode')
          .replace(queryParameters: {'query': '$cityName, $countryCode'});

      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );

      print('Geocoding response: ${response.statusCode} ${response.body}');

      // CORRECTION : Parsing sécurisé des coordonnées
      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is List && data.isNotEmpty) {
          return LatLng(
            double.tryParse(data[0]['lat'].toString()) ?? 0.0,
            double.tryParse(data[0]['lon'].toString()) ?? 0.0,
          );
        }
        else if (data is Map && data.containsKey('error')) {
          throw data['error'] as String;
        }
        else {
          throw 'Aucun résultat de géocodage trouvé';
        }
      }
      else {
        throw 'Erreur serveur (${response.statusCode})';
      }
    }
    // CORRECTION : Meilleure gestion des exceptions
    on FormatException catch (e) {
      print('FormatException: ${e.message}');
      throw 'Format de réponse invalide';
    }
    catch (e) {
      print('Geocoding error: $e');
      rethrow;
    }
  }

  Future<Weather> _fetchWeather(Uri url) async {
    print('Fetching weather from: $url');

    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        try {
          return Weather.fromJson(json.decode(response.body));
        } catch (e) {
          throw 'Format de réponse invalide: ${e.toString()}';
        }
      }
      else if (response.statusCode == 401) {
        throw 'Session expirée. Veuillez vous reconnecter.';
      }
      else if (response.statusCode == 403) {
        throw 'Météo non disponible pour cette ville';
      }
      else if (response.statusCode == 500) {
        throw 'Pas de connexion internet ! Vérifiez votre connexion puis réessayer';
      }
      else {
        throw 'Erreur serveur (${response.statusCode})';
      }
    } catch (e) {
      print('Error fetching weather: $e');
      rethrow;
    }
  }

  Future<List<ForecastDay>> fetchForecast(double lat, double lon) async {
    final url = Uri.parse('$baseUrl/api/forecast').replace(queryParameters: {
      'lat': lat.toString(),
      'lon': lon.toString(),
    });

    try {
      final response = await http.get(url, headers: {'Accept': 'application/json'});

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => ForecastDay.fromJson(item)).toList();
      } else {
        throw 'Erreur serveur (${response.statusCode})';
      }
    } catch (e) {
      throw 'Erreur de connexion: ${e.toString()}';
    }
  }


  Future<List<City>> fetchCities() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/cities'),
        headers: {
          'Authorization': 'Bearer',
          'Accept': 'application/json'
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((dynamic item) => City.fromJson(item)).toList();
      } else {
        throw 'Erreur de chargement (${response.statusCode})';
      }
    } catch (e) {
      throw 'Erreur de connexion: ${e.toString()}';
    }
  }

  Future<City> addCity(City city, String token) async {
    final client = http.Client();
    try {
      final url = Uri.parse('$baseUrl/api/cities');
      final response = await client.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(city.toJson()),
      );

      // Si redirection, suivre manuellement
      if (response.statusCode == 302) {
        final redirectUrl = response.headers['location']!;
        return await _followRedirect(client, Uri.parse(redirectUrl), token);
      }

      if (response.statusCode == 201) {
        return City.fromJson(json.decode(response.body));
      } else {
        throw 'Erreur serveur (${response.statusCode}): ${response.body}';
      }
    } finally {
      client.close();
    }
  }

  Future<City> _followRedirect(http.Client client, Uri url, String token) async {
    final response = await client.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return City.fromJson(json.decode(response.body));
    } else {
      throw 'Erreur après redirection (${response.statusCode})';
    }
  }

  Future<void> deleteCity(int cityId, String token) async {
    final url = Uri.parse('$baseUrl/api/cities/$cityId');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw 'Erreur lors de la suppression de la ville (${response.statusCode})';
    }
  }
}
// Classe helper pour stocker les coordonnées
class LatLng {
  final double latitude;
  final double longitude;

  LatLng(this.latitude, this.longitude);
}