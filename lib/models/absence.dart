class Absence {
  final int? idAbsence;
  final int codMat;
  final int etudiantId;
  final DateTime dateA;
  final double nha;

  const Absence({
    this.idAbsence,
    required this.codMat,
    required this.etudiantId,
    required this.dateA,
    required this.nha,
  });

  factory Absence.fromMap(Map<String, dynamic> map) => Absence(
    idAbsence: _asInt(map['idAbsence']),
    codMat: _asInt(map['codMat']) ?? 0,
    etudiantId: _asInt(map['etudiantId']) ?? 0,
    dateA: DateTime.tryParse(map['dateA']?.toString() ?? '') ?? DateTime(1970),
    nha: _asDouble(map['nha']) ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'codMat': codMat,
    'etudiantId': etudiantId,
    'dateA': dateA.toIso8601String(),
    'nha': nha,
  };

  static int? _asInt(dynamic value) => value is int
      ? value
      : value is num
      ? value.toInt()
      : int.tryParse(value?.toString() ?? '');

  static double? _asDouble(dynamic value) => value is num
      ? value.toDouble()
      : double.tryParse(value?.toString() ?? '');
}
