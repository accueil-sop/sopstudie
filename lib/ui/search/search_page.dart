import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sopstudie/logic/theme_provider.dart';

// Tes services et modèles
import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/module_service.dart';
import 'package:sopstudie/domain/models/cours.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/domain/models/module_cours.dart';
import 'package:sopstudie/shared/widgets/app_async_view.dart';
import 'package:sopstudie/ui/cours/cours_form_page.dart';
import 'package:sopstudie/ui/devoirs/devoir_form_page.dart';
import 'package:sopstudie/ui/modules/module_form_page.dart';

// --- LA CLASSE DE DONNÉES (Celle qui manquait !) ---
class _SearchData {
  final String query;
  final List<Cours> cours;
  final List<Devoir> devoirs;
  final List<ModuleCours> modules;
  _SearchData({required this.query, required this.cours, required this.devoirs, required this.modules});
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _coursService = CoursService();
  final _devoirService = DevoirService();
  final _moduleService = ModuleService();

  final _ctrl = TextEditingController();
  String _q = "";
  late Future<_SearchData> _future;

  @override
  void initState() {
    super.initState();
    _future = _charger();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<_SearchData> _charger() async {
    final cours = await _coursService.tout();
    final devoirs = await _devoirService.tout();
    final modules = await _moduleService.tout();

    final query = _q.trim().toLowerCase();
    if (query.isEmpty) {
      return _SearchData(query: "", cours: const [], devoirs: const [], modules: const []);
    }

    bool match(String s) => s.toLowerCase().contains(query);
    return _SearchData(
      query: query,
      cours: cours.where((c) => match(c.nom)).toList(),
      devoirs: devoirs.where((d) => match(d.titre)).toList(),
      modules: modules.where((m) => match(m.titre)).toList(),
    );
  }

  void _onChanged(String v) {
    setState(() {
      _q = v;
      _future = _charger();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Recherche", style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          _buildSearchField(theme, cs),
          Expanded(
            child: AppAsyncView<_SearchData>(
              future: _future,
              onRetry: () => setState(() => _future = _charger()),
              isEmpty: (d) => d.query.isNotEmpty && d.cours.isEmpty && d.devoirs.isEmpty && d.modules.isEmpty,
              emptyTitle: "Aucun résultat",
              emptyMessage: "Essaie un autre mot-clé.",
              builder: (context, data) {
                if (data.query.isEmpty) return _buildEmptyState(cs);

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    if (data.cours.isNotEmpty) ...[
                      const _SectionTitle("Cours"),
                      ...data.cours.map((c) => _Tile(icon: Icons.school_rounded, title: c.nom, subtitle: "Ouvrir le cours", onTap: () => _ouvrirCours(c))),
                      const SizedBox(height: 20),
                    ],
                    if (data.devoirs.isNotEmpty) ...[
                      const _SectionTitle("Devoirs"),
                      ...data.devoirs.map((d) => _Tile(icon: Icons.checklist_rtl_rounded, title: d.titre, subtitle: "Ouvrir le devoir", onTap: () => _ouvrirDevoir(d))),
                      const SizedBox(height: 20),
                    ],
                    if (data.modules.isNotEmpty) ...[
                      const _SectionTitle("Modules"),
                      ...data.modules.map((m) => _Tile(icon: Icons.auto_stories_rounded, title: m.titre, subtitle: "Ouvrir le module", onTap: () => _ouvrirModule(m))),
                    ],
                    const SizedBox(height: 40),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(ThemeData theme, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 5))],
        ),
        child: TextField(
          controller: _ctrl,
          onChanged: _onChanged,
          style: TextStyle(color: cs.onSurface),
          decoration: InputDecoration(
            hintText: "Cours, TP, module...",
            hintStyle: TextStyle(color: cs.onSurfaceVariant),
            prefixIcon: Icon(Icons.search, color: cs.primary),
            suffixIcon: _q.isEmpty ? null : IconButton(onPressed: () { _ctrl.clear(); _onChanged(""); }, icon: Icon(Icons.close, color: cs.onSurfaceVariant)),
            filled: true,
            fillColor: theme.cardTheme.color,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.manage_search_rounded, size: 80, color: cs.primary.withValues(alpha: 0.15)),
          const SizedBox(height: 15),
          Text("Tape un mot-clé", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: cs.onSurface)),
          Text("Recherche dans tes projets", style: TextStyle(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }

  // --- NAVIGATION ---
  Future<void> _ouvrirCours(Cours c) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => CoursFormPage(cours: c)));
    _onChanged(_q);
  }
  Future<void> _ouvrirDevoir(Devoir d) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => DevoirFormPage(devoir: d)));
    _onChanged(_q);
  }
  Future<void> _ouvrirModule(ModuleCours m) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ModuleFormPage(idCours: m.idCours, module: m)));
    _onChanged(_q);
  }
}

// --- WIDGETS DE SOUTIEN ---
class _SectionTitle extends StatelessWidget {
  final String t;
  const _SectionTitle(this.t);
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: cs.onSurfaceVariant, letterSpacing: 1.2)),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon; final String title; final String subtitle; final VoidCallback onTap;
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.05)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: cs.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: cs.primary),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: cs.onSurface)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: cs.onSurfaceVariant),
      ),
    );
  }
}