import 'package:intl/intl.dart';

// Modèle représentant un coût associé à une culture
class Cout {
  int? id;
  final int cultureId;
  final String type;
  final double montant;
  final DateTime createdAt;
  final DateTime updatedAt;

  Cout({
    this.id,
    required this.cultureId,
    required this.type,
    required this.montant,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convertir un Map en objet Cout
  factory Cout.fromMap(Map<String, dynamic> map) {
    return Cout(
      id: map['id'],
      cultureId: map['culture_id'],
      type: map['type'],
      montant: map['montant'] is double ? map['montant'] : double.parse(map['montant'].toString()),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  // Convertir l'objet Cout en Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'culture_id': cultureId,
      'type': type,
      'montant': montant,
      'created_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(createdAt),
      'updated_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(updatedAt),
    };
  }
}
