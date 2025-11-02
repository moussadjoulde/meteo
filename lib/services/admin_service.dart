import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ma_meteo/models/user.dart';
import 'package:ma_meteo/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class AdminService {
  final String baseUrl = "http://10.0.2.2:8001";

  Future<List<AppUser>> fetchUsers() async {
    final url = Uri.parse('$baseUrl/api/admin/users');
    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => AppUser.fromJson(json)).toList();
    } else {
      throw 'Erreur de chargement (${response.statusCode})';
    }
  }

  Future<void> deleteUser(int userId) async {
    final url = Uri.parse('$baseUrl/api/admin/users/$userId');
    final response = await http.delete(url);

    if (response.statusCode != 204) {
      throw 'Erreur de suppression (${response.statusCode})';
    }
  }
}