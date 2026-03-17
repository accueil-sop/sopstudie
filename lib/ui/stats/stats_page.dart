import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sopstudie/logic/theme_provider.dart';
import 'package:sopstudie/logic/stats_logic.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final _logic = StatsLogic();
  late Future<StatsResume> _future;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  // FIX : On force le rechargement de la logique de filtrage
  void _charger() {
    _future = _logic.charger();
  }

  Future<void> _recharger() async {
    if (mounted) setState(() => _charger());
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Analytiques",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: cs.onSurface)),
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: cs.primary),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: FutureBuilder<StatsResume>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return _SopLoaderInternal(color: cs.primary);
          }

          final data = snap.data;

          // OPTIMISATION : Si aucun devoir actif n'existe, on affiche l'état vide
          if (data == null || (data.totalDevoirs == 0 && data.totalModules == 0)) {
            return _buildEmptyState(cs);
          }

          return RefreshIndicator(
            onRefresh: _recharger,
            child: ListView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.symmetric(horizontal: 25),
              children: [
                const SizedBox(height: 10),
                _buildHeroStats(data, cs),
                const SizedBox(height: 35),
                _sectionHeader("PROGRESSION ACTUELLE", cs),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _RadialChartCard(
                        label: "Devoirs",
                        ratio: data.ratioDevoirs,
                        color: cs.primary,
                        count: "${data.devoirsRendus}/${data.totalDevoirs}",
                        theme: theme,
                        cs: cs,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _RadialChartCard(
                        label: "Modules",
                        ratio: data.ratioModules,
                        color: const Color(0xFF00C853),
                        count: "${data.modulesCompris}/${data.totalModules}",
                        theme: theme,
                        cs: cs,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 35),
                _sectionHeader("DÉTAILS DU SEMESTRE", cs),
                const SizedBox(height: 18),
                _GrilleStats(
                    theme: theme,
                    cs: cs,
                    items: [
                      _StatItem("Total Actifs", data.totalDevoirs.toString(), Icons.checklist_rtl_rounded, Colors.blue),
                      _StatItem("Temps Focus", "${data.chargeMinutes} min", Icons.timer_rounded, Colors.orange),
                      _StatItem("Urgents", data.devoirsUrgents.toString(), Icons.bolt_rounded, Colors.redAccent),
                      _StatItem("À réviser", data.modulesARevoir.toString(), Icons.history_rounded, Colors.teal),
                    ]
                ),
                const SizedBox(height: 150),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroStats(StatsResume data, ColorScheme cs) {
    final score = ((data.ratioDevoirs + data.ratioModules) / 2 * 100).round();

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, cs.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: cs.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Efficacité Globale", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 10),
          Row(
            children: [
              Text("$score%", style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900)),
              const SizedBox(width: 15),
              const Icon(Icons.trending_up_rounded, color: Colors.greenAccent, size: 30),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insights_rounded, size: 80, color: cs.primary.withValues(alpha: 0.1)),
          const SizedBox(height: 20),
          Text("Aucune donnée active", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: cs.onSurface)),
          const SizedBox(height: 8),
          Text("Ajoute un TP pour voir tes stats !", style: TextStyle(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, ColorScheme cs) {
    return Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: cs.onSurfaceVariant, letterSpacing: 1.5));
  }
}

// --- COMPOSANTS INTERNES ---

class _RadialChartCard extends StatelessWidget {
  final String label; final double ratio; final Color color; final String count;
  final ThemeData theme; final ColorScheme cs;
  const _RadialChartCard({required this.label, required this.ratio, required this.color, required this.count, required this.theme, required this.cs});

  @override
  Widget build(BuildContext context) {
    final pct = (ratio * 100).round();
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: cs.shadow.withValues(alpha: 0.05), blurRadius: 15)],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 75, height: 75,
                child: CircularProgressIndicator(
                  value: ratio, strokeWidth: 8, strokeCap: StrokeCap.round,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Text("$pct%", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: cs.onSurface)),
            ],
          ),
          const SizedBox(height: 15),
          Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: cs.onSurface)),
          Text(count, style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _GrilleStats extends StatelessWidget {
  final List<_StatItem> items; final ThemeData theme; final ColorScheme cs;
  const _GrilleStats({required this.items, required this.theme, required this.cs});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, mainAxisExtent: 90, crossAxisSpacing: 15, mainAxisSpacing: 15,
      ),
      itemBuilder: (context, i) {
        final it = items[i];
        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              Icon(it.icone, color: it.color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(it.label, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 9, fontWeight: FontWeight.w800), maxLines: 1),
                    Text(it.valeur, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: cs.onSurface)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem {
  final String label; final String valeur; final IconData icone; final Color color;
  _StatItem(this.label, this.valeur, this.icone, this.color);
}

class _SopLoaderInternal extends StatefulWidget {
  final Color color;
  const _SopLoaderInternal({required this.color});
  @override
  State<_SopLoaderInternal> createState() => __SopLoaderInternalState();
}

class __SopLoaderInternalState extends State<_SopLoaderInternal> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: Tween(begin: 1.0, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
        child: Icon(Icons.insights_rounded, color: widget.color, size: 50),
      ),
    );
  }
}