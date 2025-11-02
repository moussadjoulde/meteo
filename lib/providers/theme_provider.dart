import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;
  List<Color> _gradientColors = [Color(0xFF4776E6), Color(0xFF8E54E9)];

  bool get isDarkMode => _isDarkMode;
  List<Color> get gradientColors => _gradientColors;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool('isDarkMode', _isDarkMode);
    });
    notifyListeners();
  }

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;

    final color1 = prefs.getInt('gradientColor1') ?? 0xFF4776E6;
    final color2 = prefs.getInt('gradientColor2') ?? 0xFF8E54E9;
    _gradientColors = [Color(color1), Color(color2)];

    notifyListeners();
  }

  void setGradientColors(List<Color> colors) {
    _gradientColors = colors;

    SharedPreferences.getInstance().then((prefs) {
      prefs.setInt('gradientColor1', colors[0].value);
      prefs.setInt('gradientColor2', colors[1].value);
    });

    notifyListeners();
  }
}
