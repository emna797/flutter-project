class Classe {
  int? codClass;
  int nbreEtud;
  String nomClass;
  int? codDept;

  Classe({
    this.codClass,
    required this.nbreEtud,
    required this.nomClass,
    this.codDept,
  });

  factory Classe.fromMap(Map<String, dynamic> m) => Classe(
    codClass: _asInt(m['codClass']),
    nbreEtud: _asInt(m['nbreEtud']) ?? 0,
    nomClass: m['nomClass'] ?? '',
    codDept: _asInt(
      m['departement'] is Map ? m['departement']['codDept'] : m['codDept'],
    ),
  );

  static int? _asInt(dynamic value) => value is int
      ? value
      : value is num
      ? value.toInt()
      : value is String
      ? int.tryParse(value)
      : null;

  Map<String, dynamic> toMap() => {
    'codClass': codClass,
    'nbreEtud': nbreEtud,
    'nomClass': nomClass,
    'departement': codDept == null ? null : {'codDept': codDept},
  };
}
