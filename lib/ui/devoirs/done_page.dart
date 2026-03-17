import 'package:flutter/material.dart';

import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/logic/dashboard_logic.dart';
import 'package:sopstudie/ui/devoirs/devoir_form_page.dart';

class DonePage extends StatefulWidget {
  const DonePage({super.key});

  @override
  State<DonePage> createState() => _DonePageState();
}

class _DonePageState extends State<DonePage> {
  final DevoirService _service = DevoirService();
  late Future<List<Devoir>> _future;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() => _future = _service.rendus();
  Future<void> _recharger() async => setState(() => _charger());

  Future<void> _ouvrir(Devoir d) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DevoirFormPage(devoir: d)),
    );
    _recharger();
  }

  Future<void> _confirmerSuppression(Devoir d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer le devoir"),
        content: Text("Le devoir « ${d.titre} » sera supprimé définitivement."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text("Supprimer")),
        ],
      ),
    );

    if (ok == true && d.id != null) {
      await _service.supprimer(d.id!);
      _recharger();
    }
  }

  String _fmt(DateTime d) =>
      "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Rendus")),
      body: RefreshIndicator(
        onRefresh: _recharger,
        child: FutureBuilder<List<Devoir>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final rendus = snap.data ?? [];
            if (rendus.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history, size: 64, color: cs.primary),
                      const SizedBox(height: 12),
                      Text("Aucun rendu", style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        "Quand tu marques un devoir comme rendu, il apparaît ici.",
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Optionnel : tri par date limite desc (déjà fait en service) + sécurité
            rendus.sort((a, b) => b.dateLimite.compareTo(a.dateLimite));

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: rendus.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final d = rendus[i];
                final etiquette = DashboardLogic.etiquetteRappel(d.dateLimite);

                return Material(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => _ouvrir(d),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.task_alt, color: cs.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.titre, style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 6),
                                Text(
                                  "Date limite : ${_fmt(d.dateLimite)}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: cs.onSurfaceVariant),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: cs.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
                                  ),
                                  child: Text(
                                    etiquette,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: "Supprimer",
                            onPressed: () => _confirmerSuppression(d),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}