import 'package:flutter/material.dart';

import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/data/services/notification_service.dart';
import 'package:sopstudie/data/services/preferences_service.dart';
import 'package:sopstudie/logic/charge_logic.dart';
import 'package:sopstudie/logic/rappels_logic.dart';
import 'package:sopstudie/logic/rappels_scheduler.dart';
import 'package:sopstudie/ui/devoirs/done_page.dart';
import 'package:sopstudie/ui/settings/export_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _devoirService = DevoirService();
  bool _loadingRappels = false;

  Future<void> _testerRappels() async {
    setState(() => _loadingRappels = true);
    try {
      await NotificationService.instance.initialiser();
      await NotificationService.instance.demanderPermission();

      final rappels = await RappelsLogic.rappelsDuJour();
      for (final r in rappels) {
        await NotificationService.instance.afficher(
          id: r.idNotif,
          titre: r.titre,
          corps: r.corps,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Rappels envoyés : ${rappels.length}")),
      );
    } finally {
      if (mounted) setState(() => _loadingRappels = false);
    }
  }

  Future<void> _programmerRappels() async {
    await RappelsScheduler.programmerTous();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Rappels programmés")),
    );
  }

  Future<void> _replanifier() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Replanifier tous les devoirs"),
        content: const Text(
          "Décale automatiquement les dates limites des devoirs non rendus à partir d’aujourd’hui (1 jour d’écart).",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Replanifier"),
          ),
        ],
      ),
    );

    if (ok == true) {
      final n = await _devoirService.replanifierTout(pasJours: 1);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Devoirs replanifiés : $n")),
      );
    }
  }

  Future<void> _ouvrirHistorique() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DonePage()),
    );
  }

  Future<void> _ouvrirExport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ExportPage()),
    );
  }

  Future<void> _changerCapacite() async {
    final actuelle = await PreferencesService.getCapMinutes();
    final ctrl = TextEditingController(text: actuelle.toString());

    final int? valeur = await showDialog<int>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Capacité journalière (minutes)"),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Ex : 180"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text.trim());
              Navigator.pop(context, v);
            },
            child: const Text("Valider"),
          ),
        ],
      ),
    );

    if (valeur != null && valeur > 0) {
      await PreferencesService.setCapMinutes(valeur);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Nouvelle capacité : $valeur min/jour")),
      );
      setState(() {});
    }
  }

  Future<void> _changerHeureNotif() async {
    final actuelle = await PreferencesService.getNotifHour();
    final ctrl = TextEditingController(text: actuelle.toString());

    final int? valeur = await showDialog<int>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Heure des notifications (0–23)"),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Ex : 8"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text.trim());
              Navigator.pop(context, v);
            },
            child: const Text("Valider"),
          ),
        ],
      ),
    );

    if (valeur == null || valeur < 0 || valeur > 23) return;

    await PreferencesService.setNotifHour(valeur);
    await _programmerRappels(); // reprogramme avec la nouvelle heure

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Nouvelle heure : ${valeur.toString().padLeft(2, '0')}:00")),
    );
    setState(() {});
  }

  Future<void> _equilibrerParMinutes() async {
    final n = await ChargeLogic.equilibrerSemaineParMinutes();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          n == 0 ? "Aucune surcharge détectée" : "Charge rééquilibrée : $n déplacement(s)",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Paramètres")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Outils", style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history),
                  title: const Text("Historique (devoirs rendus)"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _ouvrirHistorique,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.download),
                  title: const Text("Export CSV"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _ouvrirExport,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Rappels", style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  "Notifications : J-7, J-4, J-1, aujourd’hui, à l’heure choisie.",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _loadingRappels ? null : _testerRappels,
                  icon: _loadingRappels
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.notifications_active),
                  label: Text(_loadingRappels ? "Envoi..." : "Tester les rappels"),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _programmerRappels,
                  icon: const Icon(Icons.schedule),
                  label: const Text("Programmer les rappels"),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _changerHeureNotif,
                  icon: const Icon(Icons.access_time),
                  label: const Text("Modifier heure notifications"),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Organisation", style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  "Capacité journalière + rééquilibrage basé sur la durée estimée.",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _changerCapacite,
                  icon: const Icon(Icons.speed),
                  label: const Text("Modifier capacité journalière"),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _equilibrerParMinutes,
                  icon: const Icon(Icons.tune),
                  label: const Text("Équilibrer la semaine"),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _replanifier,
                  icon: const Icon(Icons.event_repeat),
                  label: const Text("Replanifier tous les devoirs"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}