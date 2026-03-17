// CONSERVATION STRICTE DE TES IMPORTS
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sopstudie/app/routes.dart';
import 'package:sopstudie/ui/today/today_page.dart';
import 'package:sopstudie/ui/cours/cours_page.dart';
import 'package:sopstudie/ui/devoirs/devoirs_page.dart';
import 'package:sopstudie/ui/stats/stats_page.dart';
import 'package:sopstudie/ui/search/search_page.dart';
import 'package:sopstudie/ui/calendar/calendar_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const TodayPage(),
    const CoursPage(),
    const DevoirsPage(),
    const StatsPage(),
    const SearchPage(),
    const CalendarPage(),
  ];

  @override
  Widget build(BuildContext context) {
    // Ta couleur signature extraite de ton dashboard
    final Color colorPrimaire = const Color(0xFF673AB7);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE), // Ton gris très clair
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      // DESIGN DE LA BARRE DE NAVIGATION PREMIUM
      bottomNavigationBar: Container(
        // On détache la barre du bord pour l'effet "Flottant"
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: colorPrimaire.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(35),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              indicatorColor: colorPrimaire.withValues(alpha: 0.1),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: colorPrimaire,
                      letterSpacing: 0.5
                  );
                }
                return const TextStyle(fontSize: 10, color: Colors.grey);
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return IconThemeData(color: colorPrimaire, size: 28);
                }
                return const IconThemeData(color: Colors.grey, size: 24);
              }),
            ),
            child: NavigationBar(
              height: 75,
              selectedIndex: _currentIndex,
              elevation: 0,
              backgroundColor: Colors.white,
              // Suppression des bordures par défaut
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) => setState(() => _currentIndex = index),
              destinations: [
                _buildNavItem(Icons.today_outlined, Icons.today_rounded, "Aujourd'hui"),
                _buildNavItem(Icons.school_outlined, Icons.school_rounded, "Cours"),
                _buildNavItem(Icons.checklist_rtl_outlined, Icons.checklist_rounded, "Devoirs"),
                _buildNavItem(Icons.insights_outlined, Icons.insights_rounded, "Stats"),
                _buildNavItem(Icons.search_outlined, Icons.search_rounded, "Search"),
                _buildNavItem(Icons.calendar_month_outlined, Icons.calendar_month_rounded, "Agenda"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  NavigationDestination _buildNavItem(IconData inactive, IconData active, String label) {
    return NavigationDestination(
      icon: Icon(inactive),
      selectedIcon: Icon(active),
      label: label,
    );
  }
}