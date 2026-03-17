import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sopstudie/app/theme.dart';
import 'package:sopstudie/app/routes.dart';
import 'package:sopstudie/logic/theme_provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ... tes autres initialisations (Notification, Timezone) ...
  await initializeDateFormatting('fr_FR', null);
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const SopstudieApp(),
    ),
  );
}

class SopstudieApp extends StatelessWidget {
  const SopstudieApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Écoute du ThemeProvider pour le changement dynamique
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SOPSTUDIE',
      // --- AJOUT DE LA TRADUCTION SYSTÈME ---
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', 'FR'), // On force le français
      ],

      // CONFIGURATION DYNAMIQUE
      theme: ThemeSopstudie.clair(),
      darkTheme: ThemeSopstudie.sombre(),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,


      initialRoute: Routes.splashScreen,
      onGenerateRoute: Routes.generateRoute,
    );
  }
}