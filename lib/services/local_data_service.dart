import '../database/database_helper.dart';
import '../models/culture.dart';
import '../models/cout.dart';

// Service pour gérer toutes les opérations de base de données
class LocalDataService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // Récupérer toutes les cultures avec leurs coûts
  Future<List<Culture>> getCulturesWithCosts() async {
    final db = await _databaseHelper.database;
    
    // Récupérer toutes les cultures
    final culturesMaps = await db.query('cultures', orderBy: 'created_at DESC');
    final cultures = culturesMaps.map((map) => Culture.fromMap(map)).toList();
    
    // Pour chaque culture, récupérer ses coûts
    for (final culture in cultures) {
      final coutsMaps = await db.query(
        'couts',
        where: 'culture_id = ?',
        whereArgs: [culture.id],
      );
      
      culture.couts = coutsMaps.map((map) => Cout.fromMap(map)).toList();
    }
    
    return cultures;
  }

  // Ajouter une nouvelle culture
  Future<int> addCulture(Culture culture) async {
    final db = await _databaseHelper.database;
    final id = await db.insert('cultures', culture.toMap());
    return id;
  }

  // Mettre à jour une culture existante
  Future<void> updateCulture(Culture culture) async {
    final db = await _databaseHelper.database;
    await db.update(
      'cultures',
      culture.toMap(),
      where: 'id = ?',
      whereArgs: [culture.id],
    );
  }

  // Supprimer une culture
  Future<void> deleteCulture(int id) async {
    final db = await _databaseHelper.database;
    
    // D'abord supprimer tous les coûts associés
    await db.delete(
      'couts',
      where: 'culture_id = ?',
      whereArgs: [id],
    );
    
    // Puis supprimer la culture
    await db.delete(
      'cultures',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Ajouter un coût
  Future<int> addCout(Cout cout) async {
    final db = await _databaseHelper.database;
    final id = await db.insert('couts', cout.toMap());
    return id;
  }

  // Mettre à jour un coût
  Future<void> updateCout(Cout cout) async {
    final db = await _databaseHelper.database;
    await db.update(
      'couts',
      cout.toMap(),
      where: 'id = ?',
      whereArgs: [cout.id],
    );
  }

  // Supprimer un coût
  Future<void> deleteCout(int id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'couts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Récupérer les coûts d'une culture spécifique
  Future<List<Cout>> getCoutsByCultureId(int cultureId) async {
    final db = await _databaseHelper.database;
    final coutsMaps = await db.query(
      'couts',
      where: 'culture_id = ?',
      whereArgs: [cultureId],
    );
    
    return coutsMaps.map((map) => Cout.fromMap(map)).toList();
  }
}
