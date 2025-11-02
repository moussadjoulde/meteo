import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ma_meteo/providers/auth_provider.dart';
import 'package:ma_meteo/screens/login_screen.dart';
import 'package:ma_meteo/screens/weather_screen.dart';
import 'package:ma_meteo/providers/theme_provider.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  final authProvider = AuthProvider();
  await authProvider.loadToken();

  runApp(
      MultiProvider(
          providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: WeatherApp(),
    ),
  );
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: MaterialApp(
        title: 'Weather App',
        theme: ThemeData(
          fontFamily: 'Poppins',
          primarySwatch: MaterialColor(0xFF6A88E5, {
            50: Color(0xFFE8F0FE),
            100: Color(0xFFD6E3FC),
            200: Color(0xFFB4C9F8),
            300: Color(0xFF8EC5FC),
            400: Color(0xFF6A88E5),
            500: Color(0xFF4A6CF7),
            600: Color(0xFF3A57C7),
            700: Color(0xFF2D46A8),
            800: Color(0xFF1F3489),
            900: Color(0xFF14256A),
          }),
          scaffoldBackgroundColor: Color(0xFFF5F7FA),
          cardTheme: CardTheme(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[100],
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Color(0xFF6A88E5),
              textStyle: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6A88E5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
        home: WeatherScreen(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isAuthenticated) {
      return WeatherScreen();
    } else {
      return LoginScreen();
    }
  }
}