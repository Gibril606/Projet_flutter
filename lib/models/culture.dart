import 'package:agricalc/models/cout.dart';
import 'package:intl/intl.dart';

// Modèle représentant une culture agricole
class Culture {
  int? id;
  final String nom;
  final double surface;
  final double rendement;
  final double prixVente;
  final DateTime createdAt;
  final DateTime updatedAt;
  List<Cout> couts;

  Culture({
    this.id,
    required this.nom,
    required this.surface,
    required this.rendement,
    required this.prixVente,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.couts = const [],
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convertir un Map en objet Culture
  factory Culture.fromMap(Map<String, dynamic> map) {
    return Culture(
      id: map['id'],
      nom: map['nom'],
      surface: map['surface'] is double ? map['surface'] : double.parse(map['surface'].toString()),
      rendement: map['rendement'] is double ? map['rendement'] : double.parse(map['rendement'].toString()),
      prixVente: map['prix_vente'] is double ? map['prix_vente'] : double.parse(map['prix_vente'].toString()),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  // Convertir l'objet Culture en Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'surface': surface,
      'rendement': rendement,
      'prix_vente': prixVente,
      'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(createdAt),
      'updated_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(updatedAt),
    };
  }

  // Calculer la recette totale
  double get recette {
    return surface * rendement * prixVente;
  }

  // Calculer le coût total
  double get coutTotal {
    return couts.fold(0, (sum, cout) => sum + cout.montant);
  }

  // Calculer la marge brute
  double get margeBrute {
    return recette - coutTotal;
  }

  // Calculer le pourcentage de marge brute
  double get margePourcentage {
    return recette > 0 ? (margeBrute / recette) * 100 : 0;
  }
}
