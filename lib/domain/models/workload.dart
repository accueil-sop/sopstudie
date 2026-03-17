class WorkloadDay {
  final DateTime date; // date normalisée (00:00)
  final int plannedMinutes; // minutes planifiées après rééquilibrage
  final int rawMinutes; // minutes calculées avant capacité/rééquilibrage
  final int capacityMinutes;
  final int overflowMinutes; // excédent non placé (rare, fin de semaine)

  const WorkloadDay({
    required this.date,
    required this.plannedMinutes,
    required this.rawMinutes,
    required this.capacityMinutes,
    required this.overflowMinutes,
  });

  bool get isOverCapacity => plannedMinutes > capacityMinutes;
}

class WorkloadWeek {
  final DateTime weekStart; // lundi 00:00
  final List<WorkloadDay> days; // 7 jours
  final int totalPlannedMinutes;
  final int totalRawMinutes;
  final int totalOverflowMinutes;

  const WorkloadWeek({
    required this.weekStart,
    required this.days,
    required this.totalPlannedMinutes,
    required this.totalRawMinutes,
    required this.totalOverflowMinutes,
  });
}