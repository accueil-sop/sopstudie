// lib/ui/modules/modules_page.dart
import 'package:flutter/material.dart';

// Tes imports originaux sont TOUS conservés
import 'package:sopstudie/data/services/module_service.dart';
import 'package:sopstudie/domain/models/cours.dart';
import 'package:sopstudie/domain/models/module_cours.dart';
import 'package:sopstudie/ui/modules/module_form_page.dart';

class ModulesPage extends StatefulWidget {
  final Cours cours;
  const ModulesPage({super.key, required this.cours});

  @override
  State<ModulesPage> createState() => _ModulesPageState();
}

class _ModulesPageState extends State<ModulesPage> {
  final ModuleService _service = ModuleService();
  late Future<List<ModuleCours>> _future;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    _future = _service.pourCours(widget.cours.id!);
  }

  void _recharger() {
    setState(() => _charger());
  }

  // Tes helpers de texte et couleurs conservés à l'identique
  String _texteStatut(int statut) {
    switch (statut) {
      case 2: return "Compris";
      case 1: return "À revoir";
      default: return "Non compris";
    }
  }

  IconData _iconeStatut(int statut) {
    switch (statut) {
      case 2: return Icons.verified_rounded;
      case 1: return Icons.cached_rounded;
      default: return Icons.error_outline_rounded;
    }
  }

  Color _couleurStatut(int statut) {
    switch (statut) {
      case 2: return Colors.green;
      case 1: return Colors.orange;
      default: return Colors.red;
    }
  }

  // Ta logique de suppression et navigation intacte
  Future<void> _ouvrirFormulaire({ModuleCours? module}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ModuleFormPage(idCours: widget.cours.id!, module: module)),
    );
    _recharger();
  }

  Future<void> _confirmerSuppression(ModuleCours module) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer le module"),
        content: Text("Le module « ${module.titre} » sera supprimé."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text("Supprimer")),
        ],
      ),
    );
    if (ok == true && module.id != null) {
      await _service.supprimer(module.id!);
      _recharger();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text("Modules • ${widget.cours.nom}", style: const TextStyle(fontWeight: FontWeight.w900)), // w900 corrigé
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: const Color(0xFF673AB7),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: FutureBuilder<List<ModuleCours>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final modules = snapshot.data ?? [];
          if (modules.isEmpty) return _etatVide(context, cs);

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: modules.length,
            separatorBuilder: (_, __) => const SizedBox(height: 15),
            itemBuilder: (context, index) {
              final m = modules[index];
              final color = _couleurStatut(m.statut);

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)], // withValues corrigé
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  onTap: () => _ouvrirFormulaire(module: m),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(_iconeStatut(m.statut), color: color, size: 24),
                  ),
                  title: Text(m.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      _StatutBadge(label: _texteStatut(m.statut), color: color),
                      if ((m.note ?? "").trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(m.note!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                      ],
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => _confirmerSuppression(m),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _etatVide(BuildContext context, ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_stories_rounded, size: 80, color: cs.primary.withValues(alpha: 0.1)),
          const SizedBox(height: 15),
          const Text("Aucun chapitre ici", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const Text("Divise ton cours pour mieux apprendre", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _StatutBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatutBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}