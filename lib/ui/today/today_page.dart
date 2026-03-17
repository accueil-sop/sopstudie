import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:sopstudie/app/routes.dart';
import 'package:sopstudie/logic/theme_provider.dart';

// Services et modèles
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/module_service.dart';
import 'package:sopstudie/data/services/streak_service.dart';
import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/domain/models/module_cours.dart';
import 'package:sopstudie/domain/models/cours.dart';
import 'package:sopstudie/logic/dashboard_logic.dart';
import 'package:sopstudie/ui/devoirs/devoir_form_page.dart';

class TodayData {
  final int streak;
  final List<Devoir> devoirsActifs;
  final List<Cours> cours;
  final Devoir? urgent;
  final ModuleCours? moduleReco;

  TodayData({
    required this.streak,
    required this.devoirsActifs,
    required this.cours,
    this.urgent,
    this.moduleReco,
  });
}

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});
  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> with TickerProviderStateMixin {
  final _devoirService = DevoirService();
  final _moduleService = ModuleService();
  final _streakService = StreakService();
  final _coursService = CoursService();

  String _userName = "Cynthia";
  late Future<TodayData> _future;

  bool _isFocusMode = false;
  Devoir? _currentFocusDevoir;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _focusTimer;
  String _formattedFocusTime = "00:00:00";

  @override
  void initState() {
    super.initState();
    _loadUser();
    _charger();
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _userName = prefs.getString('userName') ?? "Cynthia");
    }
  }

  // FIX : On s'assure que le Future est bien recréé proprement
  void _charger() {
    _future = _chargerTout();
  }

  void _recharger() {
    if (mounted) setState(() => _charger());
  }

  Future<TodayData> _chargerTout() async {
    final streak = await _streakService.enregistrerOuMaj();
    final devoirs = await _devoirService.tout();
    final modules = await _moduleService.tout();
    final cours = await _coursService.tout();

    final actifs = devoirs.where((d) => d.statut != 2).toList()
      ..sort(DashboardLogic.comparer);
    final urgent = actifs.isEmpty ? null : actifs.first;

    final modulesARevoir = modules.where((m) => m.statut != 2).toList()
      ..sort((a, b) => b.majLe.compareTo(a.majLe));
    final moduleReco = modulesARevoir.isEmpty ? null : modulesARevoir.first;

    return TodayData(
      streak: streak,
      devoirsActifs: actifs,
      cours: cours,
      urgent: urgent,
      moduleReco: moduleReco,
    );
  }

  // --- ACTIONS FOCUS ---

  void _startFocus(Devoir d) async {
    await _devoirService.majStatut(d.id!, 1);
    setState(() {
      _isFocusMode = true;
      _currentFocusDevoir = d;
      _stopwatch.reset();
      _stopwatch.start();
    });
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _formattedFocusTime = _formatDuration(_stopwatch.elapsed));
      }
    });
  }

  void _stopFocus() async {
    _stopwatch.stop();
    _focusTimer?.cancel();

    final bool? done = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("Session terminée"),
        content: Text("Temps passé : $_formattedFocusTime. As-tu fini ce TP ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("PAS ENCORE")),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("OUI, TERMINÉ !", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );

    if (done == true && _currentFocusDevoir != null) {
      final titre = _currentFocusDevoir!.titre;
      await _devoirService.majStatut(_currentFocusDevoir!.id!, 2);
      _showCelebration(titre, Theme.of(context));
    }

    setState(() {
      _isFocusMode = false;
      _formattedFocusTime = "00:00:00";
    });
    _recharger();
  }

  void _showCelebration(String titre, ThemeData theme) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        Future.delayed(const Duration(seconds: 3), () => Navigator.of(ctx).pop());
        return Center(
          child: TweenAnimationBuilder(
            duration: const Duration(milliseconds: 800),
            tween: Tween<double>(begin: 0, end: 1),
            curve: Curves.elasticOut,
            builder: (context, double value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color, // FIX : Adaptatif
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.greenAccent.withValues(alpha: 0.4), blurRadius: 30, spreadRadius: 5)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars_rounded, color: Colors.orange, size: 80),
                      const SizedBox(height: 15),
                      Text("BRAVO !", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: theme.colorScheme.onSurface)),
                      Text(titre, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, "0");
    return "${two(d.inHours)}:${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 110,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bonjour, $_userName", style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant, fontWeight: FontWeight.w500)),
            Text("SOPSTUDIE", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: cs.primary)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: cs.primary),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          IconButton(
            // FIX SYNCHRO : .then((_) => _recharger()) rafraîchit la page quand on revient du profil
            onPressed: () => Navigator.pushNamed(context, Routes.profilePage).then((_) => _recharger()),
            icon: CircleAvatar(radius: 24, backgroundColor: cs.primary.withValues(alpha: 0.1), child: Icon(Icons.person_rounded, color: cs.primary)),
          ),
          const SizedBox(width: 15),
        ],
      ),
      body: FutureBuilder<TodayData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const SopLoader();
          final data = snap.data;
          if (data == null) return const Center(child: Text("Erreur de chargement"));

          return RefreshIndicator(
            onRefresh: () async => _recharger(),
            child: ListView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildStreakBadge(data.streak, theme, cs),
                const SizedBox(height: 25),

                if (data.cours.isNotEmpty) ...[
                  _sectionHeader("MES MATIÈRES", cs),
                  const SizedBox(height: 15),
                  SizedBox(
                    height: 155,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: data.cours.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 15),
                      itemBuilder: (context, i) => _buildCardCours(data.cours[i], theme, cs),
                    ),
                  ),
                  const SizedBox(height: 35),
                ],

                _sectionHeader(_isFocusMode ? "CONCENTRATION ACTIVE ⚡" : "ACTION PRIORITAIRE", cs),
                const SizedBox(height: 15),

                // ANIMATION DE TRANSITION
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: _isFocusMode
                      ? _buildFocusCard(_formattedFocusTime)
                      : (data.urgent != null
                      ? _buildUrgentCard(data.urgent!)
                      : _buildNoTaskCard(theme, cs)),
                ),
                const SizedBox(height: 35),

                _sectionHeader("PLANNING À VENIR", cs),
                const SizedBox(height: 15),
                ...data.devoirsActifs.skip(data.urgent != null ? 1 : 0).take(4).map((d) => _buildCompactDevoir(d, theme, cs)),

                const SizedBox(height: 150),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- WIDGETS DE COMPOSANTS CORRIGÉS ---

  Widget _sectionHeader(String title, ColorScheme cs) => Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: cs.onSurfaceVariant, letterSpacing: 1.5));

  Widget _buildStreakBadge(int val, ThemeData theme, ColorScheme cs) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
          color: theme.cardTheme.color, // FIX : Adaptatif
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: cs.shadow.withValues(alpha: 0.05), blurRadius: 10)]
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 22),
        const SizedBox(width: 8),
        Text("$val Jours", style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
      ]),
    ),
  );

  Widget _buildCardCours(Cours c, ThemeData theme, ColorScheme cs) {
    final color = Color(c.couleur);
    return Container(
      width: 160,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: theme.cardTheme.color, // FIX : Adaptatif
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 20, offset: const Offset(0, 8))]
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.class_rounded, color: color, size: 28),
        const SizedBox(height: 12),
        Text(c.nom, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: cs.onSurface), maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(c.semestre, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildUrgentCard(Devoir d) {
    const color = Color(0xFF673AB7);
    return Container(
      key: ValueKey(d.id),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(35), boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 30, offset: const Offset(0, 12))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text("URGENT", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900)),
          Text(DashboardLogic.etiquetteRappel(d.dateLimite), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 14),
        Text(d.titre, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _startFocus(d),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: color, padding: const EdgeInsets.symmetric(vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text("DÉMARRER FOCUS", style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        )
      ]),
    );
  }

  Widget _buildFocusCard(String time) {
    const color = Color(0xFF00C853);
    return Container(
      key: const ValueKey('focus'),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(35), boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 30, offset: const Offset(0, 12))]),
      child: Column(children: [
        Text(time, style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900, letterSpacing: 3, fontFamily: 'monospace')),
        const SizedBox(height: 25),
        ElevatedButton.icon(
          onPressed: _stopFocus,
          icon: const Icon(Icons.stop_circle_rounded),
          label: const Text("ARRÊTER LA SESSION"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: color, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        )
      ]),
    );
  }

  Widget _buildCompactDevoir(Devoir d, ThemeData theme, ColorScheme cs) {
    final label = DashboardLogic.etiquetteRappel(d.dateLimite);
    final isUrgent = label == "Aujourd'hui" || label == "En retard";
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          color: theme.cardTheme.color, // FIX : Adaptatif
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: cs.shadow.withValues(alpha: 0.03), blurRadius: 10)]
      ),
      child: ListTile(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DevoirFormPage(devoir: d))).then((_) => _recharger()),
        leading: Icon(Icons.assignment_rounded, color: isUrgent ? Colors.redAccent : Colors.blueAccent),
        title: Text(d.titre, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: cs.onSurface)),
        subtitle: Text(label, style: TextStyle(color: isUrgent ? Colors.redAccent : cs.onSurfaceVariant, fontSize: 12)),
        trailing: IconButton(onPressed: () => _devoirService.supprimer(d.id!).then((_) => _recharger()), icon: Icon(Icons.delete_outline_rounded, size: 20, color: cs.onSurfaceVariant)),
      ),
    );
  }

  Widget _buildNoTaskCard(ThemeData theme, ColorScheme cs) {
    return Container(
      key: const ValueKey('empty'),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: theme.cardTheme.color, // FIX : Adaptatif
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: cs.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              "Tout est à jour ! Profite bien de ta journée.",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SOPLOADER SÉCURISÉ ---
class SopLoader extends StatefulWidget {
  const SopLoader({super.key});
  @override
  State<SopLoader> createState() => _SopLoaderState();
}

class _SopLoaderState extends State<SopLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(child: ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Icon(Icons.school_rounded, color: cs.primary, size: 60),
    ));
  }
}