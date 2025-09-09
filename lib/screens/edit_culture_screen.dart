import 'package:agricalc/models/cout.dart';
import 'package:agricalc/models/culture.dart';
import 'package:agricalc/screens/cout_form_screen.dart';
import 'package:agricalc/services/local_data_service.dart';
import 'package:flutter/material.dart';

// Écran pour éditer une culture existante
class EditCultureScreen extends StatefulWidget {
  final Culture culture;
  final VoidCallback onSave;

  const EditCultureScreen({
    Key? key,
    required this.culture,
    required this.onSave,
  }) : super(key: key);

  @override
  _EditCultureScreenState createState() => _EditCultureScreenState();
}

class _EditCultureScreenState extends State<EditCultureScreen> {
  final LocalDataService _localDataService = LocalDataService();
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nomController;
  late TextEditingController _surfaceController;
  late TextEditingController _rendementController;
  late TextEditingController _prixVenteController;
  
  List<Cout> _couts = [];// Liste des coûts associés à la culture

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.culture.nom);
    _surfaceController = TextEditingController(text: widget.culture.surface.toString());
    _rendementController = TextEditingController(text: widget.culture.rendement.toString());
    _prixVenteController = TextEditingController(text: widget.culture.prixVente.toString());
    _loadCouts();
  }

  // Charger les coûts associés à cette culture
  Future<void> _loadCouts() async {
    try {
      final couts = await _localDataService.getCoutsByCultureId(widget.culture.id!);
      setState(() {
        _couts = couts;
      });
    } catch (e) {
      print('Erreur lors du chargement des coûts: $e');
    }
  }

  // Sauvegarder les modifications de la culture
  Future<void> _saveCulture() async {
    if (_formKey.currentState!.validate()) {
      final updatedCulture = Culture(
        id: widget.culture.id,
        nom: _nomController.text,
        surface: double.parse(_surfaceController.text),
        rendement: double.parse(_rendementController.text),
        prixVente: double.parse(_prixVenteController.text),
        createdAt: widget.culture.createdAt,
        updatedAt: DateTime.now(),
      );

      try {
        await _localDataService.updateCulture(updatedCulture);
        widget.onSave();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Culture mise à jour avec succès')),//
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
        );
      }
    }
  }

  // Supprimer un coût
  Future<void> _deleteCout(int id) async {
    try {
      await _localDataService.deleteCout(id);
      await _loadCouts(); // Recharger la liste des coûts
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coût supprimé avec succès')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la suppression: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier la culture'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveCulture,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: 'Nom de la culture',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _surfaceController,
                decoration: const InputDecoration(
                  labelText: 'Surface (hectares)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer une surface';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rendementController,
                decoration: const InputDecoration(
                  labelText: 'Rendement (kg/ha)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un rendement';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _prixVenteController,
                decoration: const InputDecoration(
                  labelText: 'Prix de vente (FCFA/kg)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un prix de vente';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Coûts associés',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ..._couts.map((cout) => Card(
                child: ListTile(
                  title: Text(cout.type),
                  subtitle: Text('${cout.montant} FCFA'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteCout(cout.id!),
                  ),
                ),
              )).toList(),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CoutFormScreen(
                        cultureId: widget.culture.id!,
                        onSave: _loadCouts,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un coût'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
