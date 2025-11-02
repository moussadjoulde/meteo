import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _role;
  String? _userEmail;

  String? get token => _token;
  bool get isAuthenticated => _token != null;
  bool get isAdmin => _role == 'admin';
  String? get userEmail => _userEmail;
  String? get role => _role;

  Future<void> setToken(String token, String role, String email) async {
    _token = token;
    _role = role;
    _userEmail = email;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('role', role);
    await prefs.setString('email', email); // Sauvegardez l'email

    notifyListeners();
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _role = prefs.getString('role');
    _userEmail = prefs.getString('email'); // Chargez l'email
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _role = null;
    _userEmail = null; // Réinitialisez l'email

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('email'); // Supprimez l'email sauvegardé

    notifyListeners();
  }
}