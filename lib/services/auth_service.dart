import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AuthService {
  final String baseUrl;

  AuthService() : baseUrl = "http://10.0.2.2:8001";

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final url = Uri.parse('$baseUrl/api/register');
      print('Register URL: $url');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password
        }),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body)['error'] ?? 'Erreur inconnue';
        throw error is Map ? error.toString() : error;
      }
    } catch (e) {
      print('Registration error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final url = Uri.parse('$baseUrl/api/login');
      print('Login URL: $url');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Vérifiez que la réponse contient bien l'email
        if (data['user'] != null && data['user']['email'] != null) {
          return data;
        } else {
          throw 'Réponse invalide du serveur';
        }
      } else {
        throw 'Email ou mot de passe incorrect';
      }
    } catch (e) {
      print('Login error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> sendResetPasswordEmail(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/password/email'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw responseData['error'] ?? 'Erreur inconnue';
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resetPassword(String email, String password, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/password/reset'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'password_confirmation': password,
          'token': token,
        }),
      );

      if (response.statusCode != 200) {
        throw json.decode(response.body)['error'] ?? 'Erreur inconnue';
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout(String token) async {
    try {
      final url = Uri.parse('$baseUrl/api/logout');
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json', // Ajouté pour la cohérence
        },
      );

      print('Logout status: ${response.statusCode}');
      print('Logout response: ${response.body}');

      if (response.statusCode != 200) {
        throw 'Erreur lors de la déconnexion (${response.statusCode})';
      }
    } catch (e) {
      print('Logout error: $e');
      rethrow;
    }
  }
}