import 'dart:convert';
import 'package:http/http.dart' as http;

class Location {
  final double? latitude;
  final double? longitude;
  final String? displayName;

  Location({this.latitude, this.longitude, this.displayName});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: double.tryParse(json['lat']?.toString() ?? ''),
      longitude: double.tryParse(json['lon']?.toString() ?? ''),
      displayName: json['display_name'],
    );
  }
}

class LocationService {
  final String baseUrl = "https://nominatim.openstreetmap.org";

  Future<List<Location>> findLocations(String query) async {
    final url = Uri.parse('$baseUrl/search')
        .replace(queryParameters: {
      'q': query,
      'format': 'json',
      'limit': '1'
    });

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => Location.fromJson(item)).toList();
    } else {
      throw 'Erreur de géolocalisation: ${response.statusCode}';
    }
  }
}