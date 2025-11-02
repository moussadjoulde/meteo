import 'package:flutter/material.dart';
import 'package:ma_meteo/models/city.dart';
import 'package:ma_meteo/services/api_service.dart';

class AdminScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion des Villes'),
        centerTitle: true,
        backgroundColor: Color(0xFF6A88E5),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCityDialog(context),
        backgroundColor: Color(0xFF6A88E5),
        child: Icon(Icons.add),
      ),
      body: FutureBuilder<List<City>>(
        future: _fetchCities(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erreur de chargement'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Aucune ville trouvée'));
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final city = snapshot.data![index];
              return _buildCityCard(city);
            },
          );
        },
      ),
    );
  }

  Widget _buildCityCard(City city) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: Color(0xFFE8F0FE),
          child: Text(
            city.countryCode,
            style: TextStyle(color: Color(0xFF6A88E5), fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          city.name,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete, color: Colors.red[300]),
          onPressed: () => _deleteCity(city.id),
        ),
      ),
    );
  }

  void _showAddCityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Ajouter une ville',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 24),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Nom de la ville',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Code pays (ex: FR)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Annuler', style: TextStyle(color: Colors.grey)),
                    ),
                    SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () => _addCity(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF6A88E5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Ajouter', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Future<List<City>> _fetchCities() async {
    String token = "YOUR_TOKEN"; // à remplacer
    return await ApiService().fetchCities();
  }

  void _deleteCity(int id) {
    print("Delete city with id $id");
    // TODO: appeler l'API pour supprimer la ville
  }

  void _addCity() {
    print("Add city");
    // TODO: appeler l'API pour ajouter la ville
  }
}
