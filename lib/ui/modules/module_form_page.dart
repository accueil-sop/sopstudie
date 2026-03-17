// lib/ui/modules/module_form_page.dart
import 'package:flutter/material.dart';
import 'package:sopstudie/data/services/module_service.dart';
import 'package:sopstudie/domain/models/module_cours.dart';

class ModuleFormPage extends StatefulWidget {
  final int idCours;
  final ModuleCours? module;

  const ModuleFormPage({super.key, required this.idCours, this.module});

  @override
  State<ModuleFormPage> createState() => _ModuleFormPageState();
}

class _ModuleFormPageState extends State<ModuleFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ModuleService _service = ModuleService();

  late final TextEditingController _titreCtrl;
  late final TextEditingController _noteCtrl;
  int _statut = 0;

  @override
  void initState() {
    super.initState();
    _titreCtrl = TextEditingController(text: widget.module?.titre ?? "");
    _noteCtrl = TextEditingController(text: widget.module?.note ?? "");
    _statut = widget.module?.statut ?? 0;
  }

  @override
  void dispose() {
    _titreCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  // Ta logique d'enregistrement originale préservée
  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    final module = ModuleCours(
      id: widget.module?.id,
      idCours: widget.idCours,
      titre: _titreCtrl.text,
      statut: _statut,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      majLe: DateTime.now(),
    );
    if (widget.module == null) {
      await _service.inserer(module);
    } else {
      await _service.modifier(module);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final color = _statut == 2 ? Colors.green : (_statut == 1 ? Colors.orange : Colors.red);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(title: Text(widget.module != null ? "Modifier le chapitre" : "Nouveau chapitre")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("DÉTAILS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _titreCtrl,
                      decoration: const InputDecoration(labelText: "Titre du chapitre", prefixIcon: Icon(Icons.title_rounded)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? "Champ obligatoire" : null,
                    ),
                    const SizedBox(height: 25),
                    const Text("COMPRÉHENSION", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 15),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 0, label: Text("Non compris"), icon: Icon(Icons.close)),
                        ButtonSegment(value: 1, label: Text("À revoir"), icon: Icon(Icons.refresh)),
                        ButtonSegment(value: 2, label: Text("Compris"), icon: Icon(Icons.check)),
                      ],
                      selected: {_statut},
                      onSelectionChanged: (s) => setState(() => _statut = s.first),
                    ),
                    const SizedBox(height: 25),
                    TextFormField(
                      controller: _noteCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: "Notes personnelles", hintText: "Ex: Formule à retenir..."),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _enregistrer,
                icon: const Icon(Icons.save_rounded),
                label: const Text("ENREGISTRER LE MODULE", style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: const Color(0xFF673AB7),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}