import 'dart:io';

import 'package:agricalc/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// Importation et initialisation de sqflite_ffi pour le support desktop

Future<void> main() async {
  // Initialisation Flutter 
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialisation conditionnelle de sqflite selon la plateforme
  if (Platform.isWindows || Platform.isLinux) {
    // Initialisation FFI pour desktop
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  } else if (Platform.isAndroid || Platform.isIOS) {
    
  }

  runApp(const AgriCalcApp());
}

class AgriCalcApp extends StatelessWidget {
  const AgriCalcApp({Key? key}) : super(key: key);
//
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgriCalc Mobile',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const DashboardScreen(),
    );
  }
}
