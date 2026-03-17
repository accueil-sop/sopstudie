import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // INDISPENSABLE
import 'package:sopstudie/logic/theme_provider.dart'; // INDISPENSABLE
import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/domain/models/cours.dart';
import 'package:sopstudie/ui/cours/cours_form_page.dart';
import 'package:sopstudie/ui/modules/modules_page.dart';

class CoursPage extends StatefulWidget {
  const CoursPage({super.key});
  @override
  State<CoursPage> createState() => _CoursPageState();
}

class _CoursPageState extends State<CoursPage> {
  final CoursService _service = CoursService();
  late Future<List<Cours>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.tout(); // Initialisation directe
  }

  // FIX : On force une nouvelle instance de Future pour que le FutureBuilder "clignote"
  void _recharger() {
    setState(() {
      _future = _service.tout();
    });
  }

  Future<void> _ouvrirFormulaire({Cours? cours}) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => CoursFormPage(cours: cours)));
    _recharger();
  }

  Future<void> _supprimerCours(Cours c) async {
    if (c.id == null) return;

    final bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("Supprimer ?", style: TextStyle(fontWeight: FontWeight.w900)),
        content: Text("Voulez-vous vraiment supprimer '${c.nom}' ?"),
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
      await _service.supprimer(c.id!);
      // Petit feedback visuel pour être sûre que l'action a eu lieu
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${c.nom} supprimé"), behavior: SnackBarBehavior.floating)
        );
      }
      _recharger(); // On recharge la liste après la suppression
    }
  }

  @override
  Widget build(BuildContext context) {
    // RÉCUPÉRATION DU THÈME GLOBAL
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // FIX : Fond dynamique
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 90,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Padding(
          padding: const EdgeInsets.only(top: 15),
          child: Text("Mes Cours",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: cs.primary)),
        ),
        actions: [
          // AJOUT DU BOUTON DE THÈME ICI AUSSI
          IconButton(
            icon: Icon(themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: cs.primary),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          const SizedBox(width: 10),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: cs.primary, // FIX : Utilise le violet global
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text("AJOUTER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
      ),
      body: FutureBuilder<List<Cours>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(child: CircularProgressIndicator(color: cs.primary));
          }

          final cours = snapshot.data ?? [];
          if (cours.isEmpty) return _buildEmptyState(cs);

          return GridView.builder(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              childAspectRatio: 0.82,
            ),
            itemCount: cours.length,
            itemBuilder: (context, index) {
              final c = cours[index];
              return _CoursCard(
                cours: c,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ModulesPage(cours: c))),
                onEdit: () => _ouvrirFormulaire(cours: c),
                onDelete: () => _supprimerCours(c),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_stories_rounded, size: 80, color: cs.primary.withValues(alpha: 0.1)),
          const SizedBox(height: 20),
          Text("Aucun cours enregistré",
              style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurfaceVariant, fontSize: 16)),
        ],
      ),
    );
  }
}

class _CoursCard extends StatelessWidget {
  final Cours cours;
  final VoidCallback onTap, onEdit, onDelete;

  const _CoursCard({required this.cours, required this.onTap, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final colorPropre = Color(cours.couleur);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color, // FIX : La carte devient sombre toute seule
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: colorPropre.withValues(alpha: 0.12), blurRadius: 20, offset: const Offset(0, 8))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: colorPropre.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.class_rounded, color: colorPropre, size: 20),
                    ),
                    PopupMenuButton<int>(
                      icon: Icon(Icons.more_horiz_rounded, color: cs.onSurfaceVariant),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      onSelected: (val) => val == 1 ? onEdit() : onDelete(),
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(value: 1, child: Row(children: [Icon(Icons.edit_rounded, size: 18), SizedBox(width: 8), Text("Modifier")])),
                        const PopupMenuItem(value: 2, child: Row(children: [Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18), SizedBox(width: 8), Text("Supprimer", style: TextStyle(color: Colors.red))])),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                    cours.nom,
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: cs.onSurface),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis
                ),
                const SizedBox(height: 6),
                Text(
                  cours.enseignant,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Text(
                    cours.semestre,
                    style: TextStyle(color: colorPropre, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.5)
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}