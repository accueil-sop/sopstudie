import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _devoirService = DevoirService();

  // Future pour charger les devoirs rendus et le temps total
  late Future<Map<String, dynamic>> _historyData;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    _historyData = _chargerDonnees();
  }

  Future<Map<String, dynamic>> _chargerDonnees() async {
    final rendus = await _devoirService.rendus();
    final minutes = await _devoirService.totalMinutesEtude();
    return {'liste': rendus, 'minutes': minutes};
  }

  @override
  Widget build(BuildContext context) {
    const colorP = Color(0xFF673AB7);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Succès & Historique", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _historyData,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: colorP));
          }

          final devoirs = snap.data?['liste'] as List<Devoir>;
          final totalMinutes = snap.data?['minutes'] as int;

          if (devoirs.isEmpty) {
            return _buildEmptyState();
          }

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 25),
            children: [
              // --- CARTE RÉSUMÉ PREMIUM ---
              _buildStatsHero(devoirs.length, totalMinutes, colorP),

              const SizedBox(height: 35),
              const Text("TES RÉUSSITES", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
              const SizedBox(height: 15),

              // --- LISTE DES DEVOIRS ---
              ...devoirs.map((d) => _buildHistoryItem(d)),

              const SizedBox(height: 50),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsHero(int count, int minutes, Color color) {
    final heures = (minutes / 60).floor();
    final minsRestantes = minutes % 60;

    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          const Icon(Icons.emoji_events_rounded, color: Colors.orangeAccent, size: 50),
          const SizedBox(height: 15),
          const Text("Félicitations Sopkoutie !", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text("Tu as déjà validé $count devoirs ce semestre.", style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
          const Divider(color: Colors.white24, height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniStat("Temps investi", "${heures}h ${minsRestantes}m"),
              _buildMiniStat("Moyenne", "4.8/5"), // Exemple de data
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String val) {
    return Column(
      children: [
        Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
      ],
    );
  }

  Widget _buildHistoryItem(Devoir d) {
    final dateFmt = DateFormat('dd MMM yyyy', 'fr_FR').format(d.dateLimite);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.titre, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                Text("Terminé le $dateFmt", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text("${d.dureeEstimee} min", style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF673AB7), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 80, color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 20),
          const Text("Aucun devoir rendu pour le moment.", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          const Text("Tes futurs succès apparaîtront ici !", style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}