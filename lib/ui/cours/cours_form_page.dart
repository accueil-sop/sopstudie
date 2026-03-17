import 'package:flutter/material.dart';
import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/domain/models/cours.dart';

class CoursFormPage extends StatefulWidget {
  final Cours? cours;
  const CoursFormPage({super.key, this.cours});

  @override
  State<CoursFormPage> createState() => _CoursFormPageState();
}

class _CoursFormPageState extends State<CoursFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = CoursService();

  late TextEditingController _nomCtrl, _profCtrl, _semestreCtrl;
  int _couleurSelectionnee = const Color(0xFF673AB7).value;

  final List<Color> _presetColors = [
    const Color(0xFF673AB7), const Color(0xFFE91E63), const Color(0xFF2196F3),
    const Color(0xFF4CAF50), const Color(0xFFFF9800), const Color(0xFF795548),
  ];

  @override
  void initState() {
    super.initState();
    _nomCtrl = TextEditingController(text: widget.cours?.nom ?? "");
    _profCtrl = TextEditingController(text: widget.cours?.enseignant ?? "");
    _semestreCtrl = TextEditingController(text: widget.cours?.semestre ?? "Semestre 1");
    _couleurSelectionnee = widget.cours?.couleur ?? _presetColors[0].value;
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    final cours = Cours(
      id: widget.cours?.id,
      nom: _nomCtrl.text.trim(),
      enseignant: _profCtrl.text.trim(),
      semestre: _semestreCtrl.text.trim(),
      couleur: _couleurSelectionnee,
      creeLe: widget.cours?.creeLe ?? DateTime.now(),
    );

    if (widget.cours == null) await _service.inserer(cours);
    else await _service.modifier(cours);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorPrimaire = const Color(0xFF673AB7);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.cours != null ? "Modifier le cours" : "Nouveau cours",
          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- SECTION FORMULAIRE ---
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 10))
                  ],
                ),
                child: Column(
                  children: [
                    _buildField(
                      controller: _nomCtrl,
                      label: "Nom de la matière",
                      icon: Icons.auto_stories_rounded,
                      validator: (v) => v!.isEmpty ? "Le nom est obligatoire" : null,
                    ),
                    const SizedBox(height: 20),
                    _buildField(
                      controller: _profCtrl,
                      label: "Enseignant",
                      icon: Icons.person_pin_rounded,
                    ),
                    const SizedBox(height: 20),
                    _buildField(
                      controller: _semestreCtrl,
                      label: "Semestre (ex: S1)",
                      icon: Icons.calendar_today_rounded,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 35),

              // --- SECTION COULEUR ---
              const Padding(
                padding: EdgeInsets.only(left: 10, bottom: 20),
                child: Text(
                  "IDENTITÉ VISUELLE",
                  style: TextStyle(fontWeight: FontWeight.w900, color: Colors.grey, fontSize: 11, letterSpacing: 1.5),
                ),
              ),
              _buildColorPicker(),

              const SizedBox(height: 50),

              // --- BOUTON SAUVEGARDER ---
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: colorPrimaire.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8))
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _enregistrer,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 70),
                    backgroundColor: colorPrimaire,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    elevation: 0,
                  ),
                  child: const Text(
                    "SAUVEGARDER LE COURS",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1),
                  ),
                ),
              ),
              // FIX : Espace de sécurité pour le clavier sur Pixel 6
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500, fontSize: 13),
        prefixIcon: Icon(icon, color: const Color(0xFF673AB7), size: 20),
        filled: true,
        fillColor: const Color(0xFFF8F9FE),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFF673AB7), width: 1.5),
        ),
        floatingLabelStyle: const TextStyle(color: Color(0xFF673AB7), fontWeight: FontWeight.w900),
      ),
    );
  }

  Widget _buildColorPicker() {
    return Center(
      child: Wrap(
        spacing: 15,
        runSpacing: 15,
        children: _presetColors.map((c) {
          final isSelected = _couleurSelectionnee == c.value;
          return GestureDetector(
            onTap: () => setState(() => _couleurSelectionnee = c.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                boxShadow: [
                  if (isSelected)
                    BoxShadow(color: c.withValues(alpha: 0.5), blurRadius: 15, spreadRadius: 2)
                  else
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5)
                ],
                border: isSelected ? Border.all(color: Colors.white, width: 4) : null,
              ),
              child: isSelected ? const Icon(Icons.check_rounded, color: Colors.white, size: 28) : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}