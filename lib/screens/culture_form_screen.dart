import 'package:agricalc/models/culture.dart';
import 'package:agricalc/services/local_data_service.dart';
import 'package:flutter/material.dart';

// Écran pour ajouter ou modifier une culture
class CultureFormScreen extends StatefulWidget {
  final Culture? culture;
  final VoidCallback? onSave;

  const CultureFormScreen({
    Key? key,
    this.culture,
    this.onSave,
  }) : super(key: key);

  @override
  _CultureFormScreenState createState() => _CultureFormScreenState();
}
// État du formulaire de culture
class _CultureFormScreenState extends State<CultureFormScreen> {
  final LocalDataService _localDataService = LocalDataService();
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nomController;
  late TextEditingController _surfaceController;
  late TextEditingController _rendementController;
  late TextEditingController _prixVenteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    
    _nomController = TextEditingController(text: widget.culture?.nom ?? '');
    _surfaceController = TextEditingController(
        text: widget.culture?.surface.toString() ?? '');
    _rendementController = TextEditingController(
        text: widget.culture?.rendement.toString() ?? '');
    _prixVenteController = TextEditingController(
        text: widget.culture?.prixVente.toString() ?? '');
  }

  @override
  void dispose() {
    _nomController.dispose();
    _surfaceController.dispose();
    _rendementController.dispose();
    _prixVenteController.dispose();
    super.dispose();
  }
// Sauvegarder la culture (ajout ou modification)
  Future<void> _saveCulture() async {
    if (_formKey.currentState!.validate() && !_isSaving) {
      setState(() {
        _isSaving = true;
      });

      try {
        final culture = Culture(
          id: widget.culture?.id,
          nom: _nomController.text,
          surface: double.parse(_surfaceController.text),
          rendement: double.parse(_rendementController.text),
          prixVente: double.parse(_prixVenteController.text),
        );

        if (widget.culture == null) {
          await _localDataService.addCulture(culture);
        } else {
          await _localDataService.updateCulture(culture);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.culture == null 
                ? 'Culture ajoutée avec succès' 
                : 'Culture modifiée avec succès'),
            duration: const Duration(seconds: 2),
          ),
        );

        // Appeler le callback et naviguer
        widget.onSave?.call();
        
        // Utiliser une navigation robuste
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          // Solution de secours si la navigation normale échoue
          Navigator.of(context, rootNavigator: true).pop();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la sauvegarde: $e')),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }
// Formulaire pour ajouter ou modifier une culture
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.culture == null 
              ? 'Ajouter une culture' 
              : 'Modifier la culture',
        ),
        backgroundColor: Colors.green[700],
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
                  labelText: 'Nom de la culture *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nom pour la culture';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _surfaceController,
                decoration: const InputDecoration(
                  labelText: 'Surface (hectares) *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer la surface';
                  }
                  final surface = double.tryParse(value);
                  if (surface == null || surface <= 0) {
                    return 'Veuillez entrer une surface valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rendementController,
                decoration: const InputDecoration(
                  labelText: 'Rendement (kg/ha) *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le rendement';
                  }
                  final rendement = double.tryParse(value);
                  if (rendement == null || rendement <= 0) {
                    return 'Veuillez entrer un rendement valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _prixVenteController,
                decoration: const InputDecoration(
                  labelText: 'Prix de vente (FCFA/kg) *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le prix de vente';
                  }
                  final prix = double.tryParse(value);
                  if (prix == null || prix <= 0) {
                    return 'Veuillez entrer un prix valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveCulture,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
