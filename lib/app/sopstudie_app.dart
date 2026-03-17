// lib/app/sopstudie_app.dart
import 'package:flutter/material.dart';
import 'package:sopstudie/app/theme.dart';
import 'package:sopstudie/app/routes.dart'; // FIX : Import indispensable pour 'Routes'

class SopstudieApp extends StatelessWidget {
  const SopstudieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SOPSTUDIE',

      // Utilisation du thème centralisé
      theme: ThemeSopstudie.clair(),

      // FIX : On enlève 'home' car on utilise 'initialRoute' avec 'onGenerateRoute'
      // Cela évite que l'application ne sache pas quel écran afficher en premier.
      initialRoute: Routes.splashScreen,

      // Gestionnaire de routes dynamique
      onGenerateRoute: Routes.generateRoute,
    );
  }
}