class Devoir {
  final int? id;
  final int idCours;

  final String titre;
  final String? details;

  final DateTime dateLimite;

  /// 0 = à faire, 1 = en cours, 2 = rendu
  final int statut;

  /// 0 = basse, 1 = normale, 2 = haute
  final int priorite;

  /// minutes
  final int dureeEstimee;

  final DateTime creeLe;

  const Devoir({
    this.id,
    required this.idCours,
    required this.titre,
    this.details,
    required this.dateLimite,
    this.statut = 0,
    this.priorite = 1,
    this.dureeEstimee = 60,
    required this.creeLe,
  });

  Devoir copyWith({
    int? id,
    int? idCours,
    String? titre,
    String? details,
    DateTime? dateLimite,
    int? statut,
    int? priorite,
    int? dureeEstimee,
    DateTime? creeLe,
  }) {
    return Devoir(
      id: id ?? this.id,
      idCours: idCours ?? this.idCours,
      titre: titre ?? this.titre,
      details: details ?? this.details,
      dateLimite: dateLimite ?? this.dateLimite,
      statut: statut ?? this.statut,
      priorite: priorite ?? this.priorite,
      dureeEstimee: dureeEstimee ?? this.dureeEstimee,
      creeLe: creeLe ?? this.creeLe,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'id_cours': idCours,
      'titre': titre,
      'details': details,
      'date_limite': dateLimite.millisecondsSinceEpoch,
      'statut': statut,
      'priorite': priorite,
      'duree_estimee': dureeEstimee,
      'cree_le': creeLe.millisecondsSinceEpoch,
    };
  }

  static Devoir fromMap(Map<String, Object?> map) {
    return Devoir(
      id: map['id'] as int?,
      idCours: map['id_cours'] as int,
      titre: map['titre'] as String,
      details: map['details'] as String?,
      dateLimite: DateTime.fromMillisecondsSinceEpoch(map['date_limite'] as int),
      statut: (map['statut'] as int?) ?? 0,
      priorite: (map['priorite'] as int?) ?? 1,
      dureeEstimee: (map['duree_estimee'] as int?) ?? 60,
      creeLe: DateTime.fromMillisecondsSinceEpoch(map['cree_le'] as int),
    );
  }
}
