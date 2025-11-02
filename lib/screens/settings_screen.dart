import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ma_meteo/providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  String _temperatureUnit = 'Celsius';
  String _language = 'Français';
  int _selectedGradientIndex = 0;

  final List<GradientOption> _gradientOptions = [
    GradientOption(
      name: 'Violet',
      colors: [Color(0xFF4776E6), Color(0xFF8E54E9)],
    ),
    GradientOption(
      name: 'Bleu Océan',
      colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
    ),
    GradientOption(
      name: 'Sunset',
      colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
    ),
    GradientOption(
      name: 'Vert Nature',
      colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
    ),
    GradientOption(
      name: 'Orangé Énergique',
      colors: [Color(0xFFFF8008), Color(0xFFFFC837)],
    ),
    GradientOption(
      name: 'Rose Passion',
      colors: [Color(0xFFFF0099), Color(0xFF493240)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    _selectedGradientIndex = _gradientOptions.indexWhere(
            (g) => g.colors[0] == themeProvider.gradientColors[0] && g.colors[1] == themeProvider.gradientColors[1]
    );
    if (_selectedGradientIndex == -1) _selectedGradientIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bool isDarkMode = themeProvider.isDarkMode;
    final Color primaryColor = Color(0xFF6A88E5);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [
              Color(0xFF121212),
              Color(0xFF2D2D2D),
            ]
                : themeProvider.gradientColors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar personnalisée
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Paramètres',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 48), // Pour centrer le titre
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Section Personnalisation
                        _buildSectionHeader('Personnalisation'),
                        SizedBox(height: 12),
                        _buildSettingsCard(
                          isDarkMode: isDarkMode,
                          children: [
                            _buildSettingItem(
                              icon: Icons.dark_mode,
                              title: 'Mode sombre',
                              isDarkMode: isDarkMode,
                              trailing: Switch(
                                value: isDarkMode,
                                activeColor: primaryColor,
                                onChanged: (value) {
                                  themeProvider.toggleTheme();
                                },
                              ),
                            ),
                            _buildDivider(isDarkMode),
                            _buildSettingItem(
                              icon: Icons.gradient,
                              title: 'Dégradé de fond',
                              isDarkMode: isDarkMode,
                              trailing: Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _gradientOptions[_selectedGradientIndex].name,
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              onTap: () => _showGradientPicker(context, themeProvider),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),

                        // Section Préférences
                        _buildSectionHeader('Préférences'),
                        SizedBox(height: 12),
                        _buildSettingsCard(
                          isDarkMode: isDarkMode,
                          children: [
                            _buildSettingItem(
                              icon: Icons.notifications,
                              title: 'Notifications',
                              isDarkMode: isDarkMode,
                              trailing: Switch(
                                value: _notifications,
                                activeColor: primaryColor,
                                onChanged: (value) {
                                  setState(() => _notifications = value);
                                },
                              ),
                            ),
                            _buildDivider(isDarkMode),
                            _buildSettingItem(
                              icon: Icons.thermostat,
                              title: 'Unité de température',
                              isDarkMode: isDarkMode,
                              trailing: DropdownButton<String>(
                                value: _temperatureUnit,
                                dropdownColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white : Colors.black,
                                ),
                                items: ['Celsius', 'Fahrenheit']
                                    .map((unit) => DropdownMenuItem(
                                  value: unit,
                                  child: Text(unit),
                                ))
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _temperatureUnit = value);
                                  }
                                },
                              ),
                            ),
                            _buildDivider(isDarkMode),
                            _buildSettingItem(
                              icon: Icons.language,
                              title: 'Langue',
                              isDarkMode: isDarkMode,
                              trailing: DropdownButton<String>(
                                value: _language,
                                dropdownColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white : Colors.black,
                                ),
                                items: ['Français', 'English', 'Español']
                                    .map((lang) => DropdownMenuItem(
                                  value: lang,
                                  child: Text(lang),
                                ))
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _language = value);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),

                        // Section À propos
                        _buildSectionHeader('À propos'),
                        SizedBox(height: 12),
                        _buildSettingsCard(
                          isDarkMode: isDarkMode,
                          children: [
                            _buildSettingItem(
                              icon: Icons.security,
                              title: 'Confidentialité',
                              isDarkMode: isDarkMode,
                              onTap: () => _showPrivacyDialog(context),
                            ),
                            _buildDivider(isDarkMode),
                            _buildSettingItem(
                              icon: Icons.help,
                              title: 'Aide et support',
                              isDarkMode: isDarkMode,
                              onTap: () => _showHelpDialog(context),
                            ),
                            _buildDivider(isDarkMode),
                            _buildSettingItem(
                              icon: Icons.info,
                              title: 'À propos',
                              isDarkMode: isDarkMode,
                              onTap: () => _showAboutDialog(context),
                            ),
                          ],
                        ),
                        SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard({
    required bool isDarkMode,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required bool isDarkMode,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Color(0xFF6A88E5).withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildDivider(bool isDarkMode) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: isDarkMode ? Colors.grey[800] : Colors.white24,
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Color(0xFF2D2D2D)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Confidentialité',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Nous prenons votre vie privée au sérieux. Toutes vos données météo sont traitées localement sur votre appareil et ne sont jamais partagées avec des tiers.',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white70
                      : Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF6A88E5),
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Compris',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Color(0xFF2D2D2D)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Aide et support',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Pour toute question ou problème, veuillez nous contacter à support@mameteo.com. Notre équipe est disponible 24/7 pour vous aider.',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white70
                      : Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF6A88E5),
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Compris',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? Color(0xFF2D2D2D) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'À propos',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Color(0xFF6A88E5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.wb_sunny, size: 40, color: Colors.white),
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: Text(
                  'Ma Météo v1.0.0',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Application météo intuitive et précise. Obtenez les prévisions pour vos villes préférées en temps réel.',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.copyright, size: 14, color: isDark ? Colors.white70 : Colors.grey[600]),
                  SizedBox(width: 5),
                  Text(
                    '2023 Ma Météo Inc.',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey[700],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF6A88E5),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Fermer',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGradientPicker(BuildContext context, ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Color(0xFF2D2D2D)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choisissez un dégradé',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                ),
              ),
              SizedBox(height: 20),
              ..._gradientOptions.asMap().entries.map((entry) {
                final index = entry.key;
                final gradient = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedGradientIndex = index);
                      themeProvider.setGradientColors(gradient.colors);
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: gradient.colors,
                        ),
                        border: Border.all(
                          color: _selectedGradientIndex == index ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          gradient.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            shadows: [
                              Shadow(
                                blurRadius: 4,
                                color: Colors.black.withOpacity(0.5),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
              SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Annuler',
                  style: TextStyle(color: Color(0xFF6A88E5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GradientOption {
  final String name;
  final List<Color> colors;

  GradientOption({required this.name, required this.colors});
}