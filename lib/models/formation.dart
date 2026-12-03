class Formation {
  int? id;
  String nom;
  int duree;

  Formation({this.id, required this.nom, required this.duree});

  factory Formation.fromMap(Map<String, dynamic> m) => Formation(
    id: _asInt(m['id']),
    nom: m['nom'] ?? '',
    duree: _asInt(m['duree']) ?? 0,
  );

  static int? _asInt(dynamic value) => value is int
      ? value
      : value is num
      ? value.toInt()
      : value is String
      ? int.tryParse(value)
      : null;

  Map<String, dynamic> toMap() => {'id': id, 'nom': nom, 'duree': duree};
}
