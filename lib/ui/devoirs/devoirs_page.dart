import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/logic/dashboard_logic.dart';
import 'package:sopstudie/ui/devoirs/devoir_form_page.dart';
import 'package:sopstudie/ui/history/history_page.dart';
import 'package:sopstudie/logic/theme_provider.dart';

class DevoirsPage extends StatefulWidget {
  const DevoirsPage({super.key});
  @override
  State<DevoirsPage> createState() => _DevoirsPageState();
}

class _DevoirsPageState extends State<DevoirsPage> {
  final DevoirService _service = DevoirService();
  late Future<List<Devoir>> _future;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  // FIX : On s'assure que le Future est bien réinitialisé
  void _charger() {
    setState(() {
      _future = _service.tout();
    });
  }

  Future<void> _recharger() async => _charger();

  Future<void> _ouvrirFormulaire({Devoir? devoir}) async {
    // FIX : .then((_) => _recharger()) permet de rafraîchir si on ferme le formulaire
    await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DevoirFormPage(devoir: devoir))
    ).then((_) => _recharger());
  }

  // AJOUT : Logique de suppression pour tes tests
  Future<void> _supprimerDevoir(Devoir d) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("Supprimer ce TP ?", style: TextStyle(fontWeight: FontWeight.w900)),
        content: Text("Voulez-vous vraiment supprimer '${d.titre}' ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("ANNULER")),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.supprimer(d.id!);
      _recharger();
    }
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
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("MES DEVOIRS",
            style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w900, fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: cs.primary
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          IconButton(
            // FIX : Refresh au retour de l'historique
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage())
            ).then((_) => _recharger()),
            icon: CircleAvatar(
                backgroundColor: cs.primary.withValues(alpha: 0.1),
                child: Icon(Icons.history_rounded, color: cs.primary, size: 20)
            ),
          ),
          const SizedBox(width: 15),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: cs.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text("NOUVEAU TP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: RefreshIndicator(
        onRefresh: _recharger,
        child: FutureBuilder<List<Devoir>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final all = snap.data ?? [];
            final devoirs = all.where((d) => d.statut != 2).toList()..sort(DashboardLogic.comparer);

            if (devoirs.isEmpty) return _buildEmptyState(cs);

            return ListView.builder(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              itemCount: devoirs.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) return _buildHeader(devoirs.length, cs);
                return _buildTaskCard(devoirs[index - 1], theme, cs);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int count, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Bonjour SOPKOUTIE,", style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
          RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 24, color: cs.onSurface, fontWeight: FontWeight.w900),
              children: [
                const TextSpan(text: "Il te reste "),
                TextSpan(text: "$count tâches", style: TextStyle(color: cs.primary)),
                const TextSpan(text: " à finir"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Devoir d, ThemeData theme, ColorScheme cs) {
    final etiquette = DashboardLogic.etiquetteRappel(d.dateLimite);
    final isUrgent = d.priorite == 2;
    final colorUrgence = isUrgent ? Colors.redAccent : cs.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: cs.shadow.withValues(alpha: 0.05), blurRadius: 20)
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => _ouvrirFormulaire(devoir: d),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBadge(etiquette.toUpperCase(), colorUrgence),
                    // AJOUT : Menu de suppression rapide
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: cs.onSurfaceVariant, size: 20),
                      onPressed: () => _supprimerDevoir(d),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(d.titre,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: cs.onSurface)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                        "Échéance : ${d.dateLimite.day}/${d.dateLimite.month}",
                        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12)
      ),
      child: Text(text,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
    );
  }

  Widget _buildEmptyState(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline_rounded, size: 60, color: cs.primary.withValues(alpha: 0.2)),
          const SizedBox(height: 15),
          Text("Zéro devoirs !", style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}