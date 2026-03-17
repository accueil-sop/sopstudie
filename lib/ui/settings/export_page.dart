// lib/ui/settings/export_page.dart
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sopstudie/data/services/csv_export_service.dart';

class ExportPage extends StatefulWidget {
  const ExportPage({super.key});
  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  final _export = CsvExportService();
  bool _loadingDevoirs = false;
  bool _loadingModules = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(title: const Text("Exportation")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildExportCard(
            title: "Devoirs",
            desc: "Export complet de tes tâches et dates limites.",
            loading: _loadingDevoirs,
            onTap: _partagerDevoirs,
            icon: Icons.assignment_returned_rounded,
          ),
          const SizedBox(height: 15),
          _buildExportCard(
            title: "Modules",
            desc: "Tes chapitres et niveaux de compréhension.",
            loading: _loadingModules,
            onTap: _partagerModules,
            icon: Icons.library_books_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildExportCard({required String title, required String desc, required bool loading, required VoidCallback onTap, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)]),
      child: Column(
        children: [
          Icon(icon, size: 40, color: const Color(0xFF673AB7)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 20),
          loading
              ? const CircularProgressIndicator()
              : FilledButton(onPressed: onTap, child: const Text("GÉNÉRER LE CSV")),
        ],
      ),
    );
  }
  // (Tes méthodes _partagerDevoirs et _partagerModules restent identiques)
  Future<void> _partagerDevoirs() async { setState(() => _loadingDevoirs = true); try { final file = await _export.exporterDevoirs(); await Share.shareXFiles([XFile(file.path)], text: "SOPSTUDIE • devoirs"); } finally { if (mounted) setState(() => _loadingDevoirs = false); } }
  Future<void> _partagerModules() async { setState(() => _loadingModules = true); try { final file = await _export.exporterModules(); await Share.shareXFiles([XFile(file.path)], text: "SOPSTUDIE • modules"); } finally { if (mounted) setState(() => _loadingModules = false); } }
}