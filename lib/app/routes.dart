// lib/app/routes.dart
import 'package:flutter/material.dart';
import 'package:sopstudie/ui/login_page.dart';
import 'package:sopstudie/ui/splash_screen.dart';
import 'package:sopstudie/ui/signup_page.dart'; // Ajouté pour l'inscription
import 'package:sopstudie/ui/pages/shell_page.dart'; // Ajouté pour le Dashboard
import 'package:sopstudie/ui/profile/profile_page.dart';
class Routes {
  static const String splashScreen = '/splash';
  static const String loginPage = '/login';
  static const String signupPage = '/signup'; // Définition de la route
  static const String shellPage = '/shell';   // Définition de la route Dashboard
  static const String profilePage = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splashScreen:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case loginPage:
        return MaterialPageRoute(builder: (_) => const LoginPage());

      case signupPage:
        return MaterialPageRoute(builder: (_) => const SignUpPage());

      case shellPage:
        return MaterialPageRoute(builder: (_) => const ShellPage());
      case profilePage:

        return MaterialPageRoute(builder: (_) => const ProfilePage());
      default:
      // En cas de route inconnue, on sécurise en revenant au Splash
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}