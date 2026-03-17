import 'package:flutter/material.dart';
import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/cours.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/logic/rappels_scheduler.dart';

class DevoirFormPage extends StatefulWidget {
  final Devoir? devoir;
  const DevoirFormPage({super.key, this.devoir});

  @override
  State<DevoirFormPage> createState() => _DevoirFormPageState();
}

class _DevoirFormPageState extends State<DevoirFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _coursService = CoursService();
  final _devoirService = DevoirService();

  late Future<List<Cours>> _futureCours;
  late final TextEditingController _titreCtrl;
  late final TextEditingController _detailsCtrl;
  late final TextEditingController _dureeCtrl;

  int? _idCours;
  int _statut = 0;
  int _priorite = 1;
  DateTime _dateLimite = DateTime.now().add(const Duration(days: 7));

  bool get _edition => widget.devoir != null;

  // --- SÉCURITÉ : Formatage manuel pour éviter le crash 'intl' ---
  String _formatDateEnFrancais(DateTime d) {
    final mois = [
      "janvier", "février", "mars", "avril", "mai", "juin",
      "juillet", "août", "septembre", "octobre", "novembre", "décembre"
    ];
    return "${d.day} ${mois[d.month - 1]} ${d.year}";
  }

  @override
  void initState() {
    super.initState();
    _futureCours = _coursService.tout();
    final d = widget.devoir;

    _titreCtrl = TextEditingController(text: d?.titre ?? "");
    _detailsCtrl = TextEditingController(text: d?.details ?? "");
    _dureeCtrl = TextEditingController(text: (d?.dureeEstimee ?? 45).toString());

    _idCours = d?.idCours;
    _statut = d?.statut ?? 0;
    _priorite = d?.priorite ?? 1;
    _dateLimite = d?.dateLimite ?? DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _titreCtrl.dispose();
    _detailsCtrl.dispose();
    _dureeCtrl.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_idCours == null) {
      _afficherMsg("Sélectionne une matière !", Colors.orange);
      return;
    }

    try {
      final devoir = Devoir(
        id: widget.devoir?.id,
        idCours: _idCours!,
        titre: _titreCtrl.text.trim(),
        details: _detailsCtrl.text.trim().isEmpty ? null : _detailsCtrl.text.trim(),
        dateLimite: _dateLimite,
        statut: _statut,
        priorite: _priorite,
        dureeEstimee: int.tryParse(_dureeCtrl.text) ?? 45,
        creeLe: widget.devoir?.creeLe ?? DateTime.now(),
      );

      int idGenere;
      if (_edition) {
        await _devoirService.modifier(devoir);
        idGenere = devoir.id!;
      } else {
        idGenere = await _devoirService.inserer(devoir);
      }

      // Programmation du rappel (en mode sécurité)
      try {
        await RappelsScheduler.programmerRappelUnique(
          id: idGenere,
          titre: "Échéance proche : ${devoir.titre}",
          description: "Ton TP est à rendre demain ! Courage.",
          date: devoir.dateLimite.subtract(const Duration(days: 1)),
        );
      } catch (e) {
        debugPrint("Erreur rappel : $e");
      }

      if (mounted) {
        _afficherMsg("TP enregistré avec succès ! ✅", Colors.green);
        Navigator.pop(context, true);
      }
    } catch (e) {
      _afficherMsg("Erreur lors de la sauvegarde : $e", Colors.red);
    }
  }

  void _afficherMsg(String m, Color c) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), backgroundColor: c, behavior: SnackBarBehavior.floating)
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const colorP = Color(0xFF673AB7);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_edition ? "Modifier le TP" : "Nouveau TP",
            style: TextStyle(fontWeight: FontWeight.w900, color: cs.onSurface)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: cs.onSurface),
      ),
      body: FutureBuilder<List<Cours>>(
        future: _futureCours,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: colorP));
          }
          final cours = snap.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader("DÉTAILS DU TRAVAIL"),
                  const SizedBox(height: 15),
                  _buildPremiumCard(theme, [
                    _buildDropdown(cours, theme),
                    const SizedBox(height: 20),
                    _buildTextField(
                        theme: theme,
                        controller: _titreCtrl,
                        label: "Titre du projet",
                        icon: Icons.edit_note_rounded,
                        validator: (v) => v!.isEmpty ? "Le titre est obligatoire" : null
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                        theme: theme,
                        controller: _dureeCtrl,
                        label: "Temps estimé (minutes)",
                        icon: Icons.timer_rounded,
                        isNumber: true // Affiche le clavier numérique
                    ),
                  ]),

                  const SizedBox(height: 35),
                  _buildSectionHeader("NIVEAU D'URGENCE"),
                  const SizedBox(height: 15),
                  _buildPrioritySelector(theme),

                  const SizedBox(height: 35),
                  _buildSectionHeader("ÉCHÉANCE"),
                  const SizedBox(height: 15),
                  _buildDatePicker(colorP, theme),

                  const SizedBox(height: 50),
                  ElevatedButton(
                    onPressed: _enregistrer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorP,
                      minimumSize: const Size(double.infinity, 75),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      elevation: 0,
                    ),
                    child: const Text("SAUVEGARDER MAINTENANT",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- WIDGETS UI ---

  Widget _buildSectionHeader(String t) => Padding(
    padding: const EdgeInsets.only(left: 10),
    child: Text(t, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.8)),
  );

  Widget _buildPremiumCard(ThemeData theme, List<Widget> children) => Container(
    padding: const EdgeInsets.all(25),
    decoration: BoxDecoration(
      color: theme.cardTheme.color,
      borderRadius: BorderRadius.circular(35),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20)],
    ),
    child: Column(children: children),
  );

  Widget _buildTextField({
    required ThemeData theme,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
    String? Function(String?)? validator
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: const Color(0xFF673AB7)),
        filled: true,
        fillColor: theme.scaffoldBackgroundColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdown(List<Cours> cours, ThemeData theme) {
    return DropdownButtonFormField<int>(
      value: _idCours,
      dropdownColor: theme.cardTheme.color,
      decoration: InputDecoration(
        labelText: "Matière",
        prefixIcon: const Icon(Icons.book_rounded, color: Color(0xFF673AB7)),
        filled: true,
        fillColor: theme.scaffoldBackgroundColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
      items: cours.map((c) => DropdownMenuItem(
          value: c.id,
          child: Text(c.nom, style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w800))
      )).toList(),
      onChanged: (v) => setState(() => _idCours = v),
      validator: (v) => v == null ? "Choisis un cours" : null,
    );
  }

  Widget _buildPrioritySelector(ThemeData theme) {
    return _buildPremiumCard(theme, [
      Row(
        children: [0, 1, 2].map((p) {
          final labels = ["BASSE", "MOYENNE", "HAUTE"];
          final icons = [Icons.low_priority, Icons.priority_high, Icons.local_fire_department_rounded];
          final colors = [Colors.blueGrey, Colors.orange, Colors.redAccent];
          final isSelected = _priorite == p;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _priorite = p),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: isSelected ? colors[p].withValues(alpha: 0.1) : theme.scaffoldBackgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? colors[p] : Colors.transparent, width: 2),
                    ),
                    child: Icon(icons[p], color: isSelected ? colors[p] : Colors.grey, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(labels[p], style: TextStyle(color: isSelected ? colors[p] : Colors.grey, fontWeight: FontWeight.w900, fontSize: 8)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    ]);
  }

  Widget _buildDatePicker(Color color, ThemeData theme) {
    return GestureDetector(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: _dateLimite,
          firstDate: DateTime.now().subtract(const Duration(days: 30)),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          locale: const Locale('fr', 'FR'),
        );
        if (d != null) setState(() => _dateLimite = d);
      },
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(30)),
        child: Row(
          children: [
            Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(Icons.calendar_today_rounded, color: color, size: 20)
            ),
            const SizedBox(width: 15),
            Text(_formatDateEnFrancais(_dateLimite),
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: theme.colorScheme.onSurface)),
            const Spacer(),
            const Icon(Icons.edit_calendar_rounded, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}