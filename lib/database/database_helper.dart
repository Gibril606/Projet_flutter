import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Configuration du chemin de la base de données selon la plateforme
    String path;
    
    if (Platform.isWindows || Platform.isLinux) {
      // Utilisation d'un chemin relatif pour desktop
      path = join(await _getDatabasePath(), 'agricalc.db');
    } else if (Platform.isAndroid || Platform.isIOS) {
      // Utilisation du getDatabasesPath() standard pour mobile
      final databasesPath = await getDatabasesPath();
      path = join(databasesPath, 'agricalc.db');
    } else {
      throw Exception('Plateforme non supportée');
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Méthode pour obtenir le chemin de la base sur desktop
  Future<String> _getDatabasePath() async {
    if (Platform.isWindows || Platform.isLinux) {
      // Pour desktop
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } else {
      // Pour mobile
      return await getDatabasesPath();
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Création de la table des cultures
    await db.execute('''
      CREATE TABLE cultures(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        surface REAL NOT NULL,
        rendement REAL NOT NULL,
        prix_vente REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Création de la table des coûts
    await db.execute('''
      CREATE TABLE couts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        culture_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        montant REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (culture_id) REFERENCES cultures (id) ON DELETE CASCADE
      )
    ''');
  }
// Fermer la base de données
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
