class Etudiant {
  int? id;
  String nom;
  String prenom;
  String? dateNais;
  int? codClass;
  int? formationId;

  Etudiant({
    this.id,
    required this.nom,
    required this.prenom,
    this.dateNais,
    this.codClass,
    this.formationId,
  });

  factory Etudiant.fromMap(Map<String, dynamic> m) {
    return Etudiant(
      id: _asInt(m['id']),
      nom: m['nom'] ?? '',
      prenom: m['prenom'] ?? '',
      dateNais: m['dateNais'] ?? m['date_nais'],

      codClass: m['classe'] is Map
          ? _asInt(m['classe']['codClass'])
          : _asInt(m['classe_cod_class']),

      formationId: m['formation'] is Map
          ? _asInt(m['formation']['id'])
          : _asInt(m['formation_id'] ?? m['formationId']),
    );
  }

  static int? _asInt(dynamic value) => value is int
      ? value
      : value is num
      ? value.toInt()
      : value is String
      ? int.tryParse(value)
      : null;

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'dateNais': dateNais,
      'classe': codClass == null ? null : {'codClass': codClass},
      'formation': formationId == null ? null : {'id': formationId},
    };
  }
}
