import 'package:agricalc/models/cout.dart';
import 'package:agricalc/models/culture.dart';
import 'package:agricalc/services/local_data_service.dart';
import 'package:flutter/material.dart';
// Écran pour ajouter un nouveau coût
class CoutFormScreen extends StatefulWidget {
  final int? cultureId;
  final List<Culture>? cultures;
  final VoidCallback? onSave;

  const CoutFormScreen({
    Key? key,
    this.cultureId,
    this.cultures,
    this.onSave,
  }) : super(key: key);

  @override
  _CoutFormScreenState createState() => _CoutFormScreenState();
}
// État du formulaire de coût
class _CoutFormScreenState extends State<CoutFormScreen> {
  final LocalDataService _localDataService = LocalDataService();
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _typeController;
  late TextEditingController _montantController;
  int? _selectedCultureId;
  List<Culture> _cultures = [];
  bool _isSaving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    _typeController = TextEditingController();
    _montantController = TextEditingController();
    _selectedCultureId = widget.cultureId;
    
    _loadCultures().then((_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _typeController.dispose();
    _montantController.dispose();
    super.dispose();
  }
// Charger les cultures pour le menu déroulant
  Future<void> _loadCultures() async {
    try {
      if (widget.cultures != null) {
        setState(() {
          _cultures = widget.cultures!;
        });
      } else {
        final cultures = await _localDataService.getCulturesWithCosts();
        if (mounted) {
          setState(() {
            _cultures = cultures;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des cultures: $e')),
        );
      }
    }
  }
// Sauvegarder le nouveau coût
  Future<void> _saveCout() async {
    if (_formKey.currentState!.validate() && !_isSaving) {
      if (_selectedCultureId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner une culture')),
        );
        return;
      }

      setState(() {
        _isSaving = true;
      });

      try {
        final cout = Cout(
          cultureId: _selectedCultureId!,
          type: _typeController.text,
          montant: double.parse(_montantController.text),
        );

        await _localDataService.addCout(cout);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Coût ajouté avec succès'),
            duration: Duration(seconds: 2),
          ),
        );

        widget.onSave?.call();
        
        // Navigation  
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: LinearProgressIndicator(),
        ),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
// Formulaire pour ajouter un coût
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un coût'),
        backgroundColor: Colors.orange[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (widget.cultureId == null) ...[
                const Text(
                  'Culture *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedCultureId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: _cultures.map((culture) {
                    return DropdownMenuItem<int>(
                      value: culture.id,
                      child: Text(culture.nom),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCultureId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Veuillez sélectionner une culture';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(
                  labelText: 'Type de coût *',
                  border: OutlineInputBorder(),
                  hintText: 'Ex: Semences, Engrais, Main d\'œuvre...',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le type de coût';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _montantController,
                decoration: const InputDecoration(
                  labelText: 'Montant (FCFA) *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le montant';
                  }
                  final montant = double.tryParse(value);
                  if (montant == null || montant <= 0) {
                    return 'Veuillez entrer un montant valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveCout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.orange.withOpacity(0.5),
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
                    : const Text('Ajouter le coût'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
