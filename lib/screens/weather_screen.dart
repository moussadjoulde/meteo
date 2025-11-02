import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ma_meteo/providers/auth_provider.dart';
import 'package:ma_meteo/screens/city_selection_screen.dart';
import 'package:ma_meteo/screens/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:ma_meteo/screens/admin_dashboard.dart';
import 'package:ma_meteo/screens/user_management_screen.dart';
import 'package:ma_meteo/screens/settings_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/forecast_day.dart';
import '../models/weather.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/city.dart';

class WeatherScreen extends StatefulWidget {
  final City? selectedCity;

  const WeatherScreen({super.key, this.selectedCity});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> with SingleTickerProviderStateMixin {
  late Future<Weather> _weatherFuture;
  bool _isLoading = false;
  String _errorMessage = '';
  bool _showFullDetails = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  Position? _currentPosition;
  String _currentCity = "Localisation en cours...";

  @override
  void initState() {
    super.initState();
    _weatherFuture = _loadWeather();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<Weather> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      Weather weather;
      if (widget.selectedCity != null) {
        weather = await _apiService.fetchWeatherForCity(
          widget.selectedCity!.name,
          widget.selectedCity!.countryCode,
        );
        setState(() => _currentCity = weather.cityName);

        final coords = await _apiService.getCityCoordinates(
          widget.selectedCity!.name,
          widget.selectedCity!.countryCode,
        );
        final forecast = await _apiService.fetchForecast(coords.latitude, coords.longitude);
        weather = weather.copyWith(forecast: forecast);
      } else {
        final position = await _getCurrentPosition();
        _currentPosition = position;

        weather = await _apiService.fetchWeather(
          position.latitude,
          position.longitude,
        );
        setState(() => _currentCity = weather.cityName);

        final forecast = await _apiService.fetchForecast(position.latitude, position.longitude);
        weather = weather.copyWith(forecast: forecast);
      }

      return weather;
    } catch (e) {
      setState(() => _errorMessage = e.toString());
      rethrow;
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      bool enabled = await Geolocator.openLocationSettings();
      if (!enabled) {
        throw 'Services de localisation désactivés';
      }
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Permissions de localisation refusées';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      bool opened = await Geolocator.openAppSettings();
      if (!opened) {
        throw 'Permissions de localisation définitivement refusées';
      }
      throw 'Permissions de localisation définitivement refusées';
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );
  }

  void _refreshWeather() {
    setState(() {
      _weatherFuture = _loadWeather();
      _showFullDetails = false;
      _animationController.reset();
      _animationController.forward();
    });
  }

  void _toggleDetails() {
    setState(() {
      _showFullDetails = !_showFullDetails;
    });
  }

  void _showCityManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CitySelectionScreen(),
      ),
    );
  }

  Future<void> _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token;

    try {
      if (token != null) {
        await _authService.logout(token);
      }
      await authProvider.logout();
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Déconnexion réussie'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de déconnexion: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final gradientColors = themeProvider.gradientColors;
    final isDarkMode = themeProvider.isDarkMode;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context, authProvider.isAuthenticated),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [const Color(0xFF121212), const Color(0xFF2D2D2D)]
                : gradientColors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Menu Button
                    IconButton(
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                      icon: Icon(Icons.menu, color: Colors.white, size: 28),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        shape: CircleBorder(),
                        padding: EdgeInsets.all(10),
                      ),
                    ),

                    // Title
                    AnimatedSwitcher(
                      duration: Duration(milliseconds: 300),
                      child: Text(
                        'Météo Actuelle',
                        key: ValueKey(_showFullDetails),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // Action Button
                    if (widget.selectedCity != null)
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      )
                    else
                      Badge(
                        backgroundColor: Colors.red,
                        smallSize: 10,
                        child: IconButton(
                          icon: Icon(Icons.notifications_none, color: Colors.white, size: 28),
                          onPressed: () {},
                        ),
                      ),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 500),
                  child: _isLoading
                      ? _buildLoadingIndicator()
                      : _errorMessage.isNotEmpty
                      ? _buildErrorState(_errorMessage)
                      : FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildWeatherContent(),
                  ),
                ),
              ),

              // Refresh Button
              Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: FloatingActionButton(
                  onPressed: _refreshWeather,
                  backgroundColor: Colors.white,
                  elevation: 8,
                  child: AnimatedRotation(
                    turns: _isLoading ? 1 : 0,
                    duration: Duration(seconds: 1),
                    child: Icon(Icons.refresh, color: Color(0xFF4776E6), size: 28),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, bool isAuthenticated) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final gradientColors = themeProvider.gradientColors;
    final isDarkMode = themeProvider.isDarkMode;

    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDarkMode
                ? [const Color(0xFF121212), const Color(0xFF2D2D2D)]
                : gradientColors,
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Drawer Header
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 30,
                    child: Icon(Icons.person, color: Color(0xFF4776E6), size: 30),
                  ),
                  SizedBox(height: 15),
                  if (authProvider.isAdmin)
                    Text('Admin', style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    )),
                  SizedBox(height: 5),
                  Text(
                    'Menu Principal',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Drawer Items
            _buildDrawerItem(
              icon: Icons.cloud,
              title: 'Météo Actuelle',
              onTap: () => Navigator.pop(context),
            ),

            _buildDrawerItem(
              icon: Icons.location_city,
              title: 'Villes Autorisées',
              onTap: () {
                Navigator.pop(context);
                _showCityManagement();
              },
            ),

            _buildDrawerItem(
              icon: Icons.settings,
              title: 'Paramètres',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
            ),

            // Admin Section
            if (authProvider.isAdmin) ...[
              Divider(color: Colors.white24, thickness: 1, indent: 20, endIndent: 20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'ADMINISTRATION',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              _buildDrawerItem(
                icon: Icons.admin_panel_settings,
                title: 'Tableau de bord',
                color: Colors.amber,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AdminDashboard()));
                },
              ),
              _buildDrawerItem(
                icon: Icons.people,
                title: 'Gestion des utilisateurs',
                color: Colors.amber,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => UserManagementScreen()));
                },
              ),
            ],

            // Auth Section
            Divider(color: Colors.white24, thickness: 1, indent: 20, endIndent: 20),
            if (isAuthenticated)
              _buildDrawerItem(
                icon: Icons.exit_to_app,
                title: 'Déconnexion',
                color: Colors.red[300],
                onTap: _logout,
              ),
            if (!isAuthenticated)
              _buildDrawerItem(
                icon: Icons.login,
                title: 'Connexion',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => LoginScreen()));
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.white70),
      title: Text(title, style: TextStyle(color: Colors.white)),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 24),
      minLeadingWidth: 24,
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator.adaptive(
            valueColor: AlwaysStoppedAnimation(Colors.white),
          ),
          SizedBox(height: 20),
          Text(
            widget.selectedCity != null
                ? 'Chargement de la météo...'
                : 'Localisation en cours...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent() {
    return FutureBuilder<Weather>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingIndicator();
        }

        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error.toString());
        }

        if (!snapshot.hasData) {
          return _buildErrorState('Aucune donnée disponible');
        }

        final weather = snapshot.data!;
        return SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Column(
            children: [
              SizedBox(height: 10),
              _buildWeatherCard(weather),
              AnimatedCrossFade(
                duration: Duration(milliseconds: 500),
                firstChild: SizedBox.shrink(),
                secondChild: _buildAdditionalDetails(weather),
                crossFadeState: _showFullDetails
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeatherCard(Weather weather) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          // City Name
          Text(
            _currentCity,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),

          // Toggle Button
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: Icon(
                _showFullDetails
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.white,
              ),
              onPressed: _toggleDetails,
            ),
          ),

          // Weather Icon
          SizedBox(height: 10),
          Hero(
            tag: 'weather-icon-${weather.cityName}',
            child: Image.network(
              'https://openweathermap.org/img/wn/${weather.icon}@4x.png',
              width: 150,
              height: 150,
              errorBuilder: (_, __, ___) => Icon(
                Icons.wb_sunny,
                size: 100,
                color: Color(0xFFFFC107),
              ),
            ),
          ),

          // Temperature
          SizedBox(height: 5),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: weather.temperature),
            duration: Duration(seconds: 1),
            builder: (_, value, __) {
              return Text(
                '${value.toStringAsFixed(1)}°C',
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black.withOpacity(0.3),
                    )
                  ],
                ),
              );
            },
          ),

          // Weather Description
          Text(
            weather.description,
            style: TextStyle(
              fontSize: 20,
              color: Colors.white70,
              fontStyle: FontStyle.italic,
            ),
          ),

          // Stats Row
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                  icon: Icons.water_drop,
                  value: '${weather.humidity}%',
                  label: 'Humidité'
              ),
              _buildStatItem(
                  icon: Icons.air,
                  value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
                  label: 'Vent'
              ),
              _buildStatItem(
                  icon: Icons.visibility,
                  value: '${weather.visibility} km',
                  label: 'Visibilité'
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({required IconData icon, required String value, required String label}) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        SizedBox(height: 8),
        Text(value, style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        )),
        SizedBox(height: 2),
        Text(label, style: TextStyle(
          fontSize: 14,
          color: Colors.white70,
        )),
      ],
    );
  }

  Widget _buildAdditionalDetails(Weather weather) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          // Weather Details
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              children: [
                Text(
                  'DÉTAILS MÉTÉO',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildDetailItem(
                        icon: Icons.thermostat,
                        title: 'Ressenti',
                        value: '${weather.feelsLike.toStringAsFixed(1)}°C'
                    ),
                    _buildDetailItem(
                        icon: Icons.speed,
                        title: 'Pression',
                        value: '${weather.pressure} hPa'
                    ),
                    _buildDetailItem(
                        icon: Icons.visibility,
                        title: 'Visibilité',
                        value: '${weather.visibility} km'
                    ),
                    _buildDetailItem(
                        icon: Icons.light_mode,
                        title: 'Indice UV',
                        value: '4.5'
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Forecast Section
          _buildForecastSection(weather.forecast),
        ],
      ),
    );
  }

  Widget _buildDetailItem({required IconData icon, required String title, required String value}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(title, style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            )),
          ),
          Text(value, style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          )),
        ],
      ),
    );
  }

  Widget _buildForecastSection(List<ForecastDay> forecast) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PRÉVISIONS SUR 5 JOURS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 18,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: BouncingScrollPhysics(),
              itemCount: forecast.length,
              separatorBuilder: (_, __) => SizedBox(width: 16),
              itemBuilder: (context, index) {
                final day = forecast[index];
                return Container(
                  width: 100,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        day.dayLabel,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Image.network(
                        'https://openweathermap.org/img/wn/${day.icon}@2x.png',
                        width: 50,
                        height: 50,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.wb_sunny, color: Colors.amber, size: 40),
                      ),
                      Text(
                        '${day.maxTemp.toStringAsFixed(0)}°',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 64, color: Colors.white),
            SizedBox(height: 24),
            Text('Météo non disponible',
                style: TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.w600)),
            SizedBox(height: 16),
            Text(
              error.contains('403') || error.contains('ville')
                  ? 'Désolé, votre ville n\'est pas prise en charge actuellement'
                  : error,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            SizedBox(height: 32),
            ElevatedButton(
              onPressed: _refreshWeather,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shadowColor: Colors.black26,
                elevation: 6,
              ),
              child: Text('Réessayer',
                  style: TextStyle(
                    color: Color(0xFF4776E6),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}