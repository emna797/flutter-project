class Departement {
  final int? codDept;
  final String nomDept;

  const Departement({required this.codDept, required this.nomDept});

  factory Departement.fromMap(Map<String, dynamic> map) => Departement(
    codDept: _asInt(map['codDept']),
    nomDept: map['nomDept']?.toString() ?? '',
  );

  static int? _asInt(dynamic value) => value is int
      ? value
      : value is num
      ? value.toInt()
      : int.tryParse(value?.toString() ?? '');

  Map<String, dynamic> toMap() => {'nomDept': nomDept};
}
