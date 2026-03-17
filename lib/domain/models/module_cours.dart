class ModuleCours {
  final int? id;
  final int idCours;
  final String titre;
  final int statut;
  final String? note;
  final DateTime majLe;

  ModuleCours({
    this.id,
    required this.idCours,
    required this.titre,
    required this.statut,
    this.note,
    required this.majLe,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'id_cours': idCours,
    'titre': titre,
    'statut': statut,
    'note': note,
    'maj_le': majLe.millisecondsSinceEpoch,
  };

  factory ModuleCours.fromMap(Map<String, dynamic> map) => ModuleCours(
    id: map['id'] as int?,
    idCours: map['id_cours'] as int,
    titre: map['titre'] as String,
    statut: map['statut'] as int,
    note: map['note'] as String?,
    majLe: DateTime.fromMillisecondsSinceEpoch(map['maj_le'] as int),
  );
}
