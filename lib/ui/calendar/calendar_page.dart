import 'package:flutter/material.dart';
import 'package:sopstudie/data/services/preferences_service.dart';
import 'package:sopstudie/domain/models/devoir.dart';
import 'package:sopstudie/logic/charge_logic.dart';
import 'package:sopstudie/ui/devoirs/devoir_form_page.dart';

class CalendarVM {
  final int capMinutes;
  final List<ChargeJour> jours;
  CalendarVM({required this.capMinutes, required this.jours});
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late Future<CalendarVM> _future;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  // FIX : Utilise 'semaine()' ou 'week()' selon la méthode définie dans ton service
  void _charger() => _future = _chargerTout();

  Future<CalendarVM> _chargerTout() async {
    final cap = await PreferencesService.getCapMinutes();
    // Utilisation de .semaine() comme dans ton code source
    final jours = await ChargeLogic.semaine();
    return CalendarVM(capMinutes: cap, jours: jours);
  }

  Future<void> _recharger() async {
    setState(() => _charger());
    await _future;
  }

  double _progress(int minutes, int capMinutes) => (capMinutes <= 0) ? 0 : (minutes / capMinutes).clamp(0.0, 1.0);

  Color _couleurCharge(int minutes, int capMinutes) {
    if (minutes >= capMinutes) return Colors.redAccent;
    if (minutes >= (capMinutes * 0.75).round()) return Colors.orangeAccent;
    return const Color(0xFF00C853);
  }

  @override
  Widget build(BuildContext context) {
    final colorPrimaire = const Color(0xFF673AB7);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 100,
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Padding(
          padding: EdgeInsets.only(top: 20),
          child: Text(
            "Charge de travail",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF673AB7), letterSpacing: 1.1),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _recharger,
        child: FutureBuilder<CalendarVM>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) return const SopLoader();
            final vm = snap.data;
            if (vm == null) return const Center(child: Text("Erreur de chargement"));

            return ListView.separated(
              // Physics pour un scroll fluide "Premium"
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 150),
              itemCount: vm.jours.length,
              separatorBuilder: (_, __) => const SizedBox(height: 20),
              itemBuilder: (context, i) {
                final j = vm.jours[i];
                final chargeColor = _couleurCharge(j.minutesTotal, vm.capMinutes);
                final progress = _progress(j.minutesTotal, vm.capMinutes);

                return Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(color: chargeColor.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 10))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_fmtJour(j.date).split(' ')[0], style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w900)),
                              Text(_fmtJour(j.date).split(' ')[1], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                            ],
                          ),
                          _BadgeCap(text: "${j.minutesTotal} / ${vm.capMinutes} min", color: chargeColor),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: chargeColor.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(chargeColor),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (j.devoirs.isEmpty)
                        const Text("Journée calme à Montbéliard ☕", style: TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic))
                      else
                        ...j.devoirs.map((d) => _DevoirRow(devoir: d, onTap: () => _ouvrir(d))),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _fmtJour(DateTime d) =>
      "${["LUNDI", "MARDI", "MERCREDI", "JEUDI", "VENDREDI", "SAMEDI", "DIMANCHE"][d.weekday - 1]} ${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}";

  Future<void> _ouvrir(Devoir d) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => DevoirFormPage(devoir: d)));
    await _recharger();
  }
}

// Widget SopLoader inclus pour éviter l'erreur "isn't a class"
class SopLoader extends StatefulWidget {
  const SopLoader({super.key});
  @override
  State<SopLoader> createState() => _SopLoaderState();
}

class _SopLoaderState extends State<SopLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.3).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Center(child: AnimatedBuilder(animation: _animation, builder: (context, child) {
      return Transform.scale(scale: _animation.value, child: const Icon(Icons.insights_rounded, color: Color(0xFF673AB7), size: 60));
    }));
  }
}

class _BadgeCap extends StatelessWidget {
  final String text; final Color color;
  const _BadgeCap({required this.text, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(15)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11)),
    );
  }
}

class _DevoirRow extends StatelessWidget {
  final Devoir devoir; final VoidCallback onTap;
  const _DevoirRow({required this.devoir, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            const Icon(Icons.assignment_rounded, size: 18, color: Color(0xFF673AB7)),
            const SizedBox(width: 12),
            Expanded(child: Text(devoir.titre, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
            Text("${devoir.dureeEstimee} min", style: const TextStyle(color: Color(0xFF673AB7), fontSize: 12, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}