class Cours {
  final int? id;
  final String nom;
  final String enseignant;
  final String semestre;
  final int couleur;
  final DateTime creeLe;

  Cours({
    this.id,
    required this.nom,
    required this.enseignant,
    required this.semestre,
    required this.couleur,
    required this.creeLe,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom.trim(),
      'enseignant': enseignant.trim(),
      'semestre': semestre.trim(),
      'couleur': couleur,
      'cree_le': creeLe.millisecondsSinceEpoch,
    };
  }

  factory Cours.fromMap(Map<String, dynamic> map) {
    return Cours(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      enseignant: map['enseignant'] as String,
      semestre: map['semestre'] as String,
      couleur: map['couleur'] as int,
      creeLe: DateTime.fromMillisecondsSinceEpoch(map['cree_le'] as int),
    );
  }

  Cours copyWith({
    int? id,
    String? nom,
    String? enseignant,
    String? semestre,
    int? couleur,
    DateTime? creeLe,
  }) {
    return Cours(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      enseignant: enseignant ?? this.enseignant,
      semestre: semestre ?? this.semestre,
      couleur: couleur ?? this.couleur,
      creeLe: creeLe ?? this.creeLe,
    );
  }
}
