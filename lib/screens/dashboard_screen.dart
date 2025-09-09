import 'package:agricalc/models/culture.dart';
import 'package:agricalc/screens/cout_form_screen.dart';
import 'package:agricalc/screens/culture_form_screen.dart';
import 'package:agricalc/screens/edit_culture_screen.dart';
import 'package:agricalc/services/local_data_service.dart';
import 'package:agricalc/widgets/culture_list.dart';
import 'package:agricalc/widgets/loadinf_indic.dart';
import 'package:flutter/material.dart';
// Écran principal du tableau de bord

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LocalDataService _localDataService = LocalDataService();
  List<Culture> _cultures = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCultures();
  }

  // Charger les cultures depuis la base de données
  Future<void> _loadCultures() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final cultures = await _localDataService.getCulturesWithCosts();
      setState(() {
        _cultures = cultures;
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur lors du chargement des cultures: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Supprimer une culture
  Future<void> _deleteCulture(int id) async {
    try {
      await _localDataService.deleteCulture(id);
      // Recharger la liste après suppression
      await _loadCultures();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Culture supprimée avec succès')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la suppression: $e')),
      );
    }
  }

  // Confirmer la suppression d'une culture
  void _confirmDeleteCulture(Culture culture) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text('Êtes-vous sûr de vouloir supprimer la culture "${culture.nom}" ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteCulture(culture.id!);
              },
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
// Construire l'interface utilisateur
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingIndicator();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriCalc - coût et marges brutes'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCultures,
          ),
        ],
      ),
      body: Column(
        children: [
          // Boutons d'action toujours visibles
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CultureFormScreen(
                          onSave: _loadCultures,
                        ),
                      ),
                    ).then((_) => _loadCultures());
                  },
                  icon: const Icon(Icons.agriculture),
                  label: const Text('Ajouter une culture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _cultures.isNotEmpty
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CoutFormScreen(
                                cultures: _cultures,
                                onSave: _loadCultures,
                              ),
                            ),
                          ).then((_) => _loadCultures());
                        }
                      : null,// Désactivé si aucune culture
                  icon: const Icon(Icons.attach_money),// icone du bouton
                  label: const Text('Ajouter un coût'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          
          // Contenu principal
          Expanded(
            child: _cultures.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _loadCultures,
                    child: ListView.builder(
                      itemCount: _cultures.length,
                      itemBuilder: (context, index) {
                        final culture = _cultures[index];
                        return CultureListItem(
                          culture: culture,
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditCultureScreen(
                                  culture: culture,
                                  onSave: _loadCultures,
                                ),
                              ),
                            ).then((_) => _loadCultures());
                          },
                          onDelete: () => _confirmDeleteCulture(culture),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // Widget pour l'état vide (aucune culture)
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.agriculture,
            size: 80,
            color: Colors.green,
          ),
          const SizedBox(height: 20),
          const Text(
            'Bienvenue sur AgriCalc !',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Commencez par ajouter votre première culture',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CultureFormScreen(
                    onSave: _loadCultures,
                  ),
                ),
              ).then((_) => _loadCultures());
            },
            icon: const Icon(Icons.add),
            label: const Text('Ajouter une culture'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}
