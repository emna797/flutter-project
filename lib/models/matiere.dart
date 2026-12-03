class Matiere {
  final int codMat;
  final String intMat;
  final String description;
  final String? typeMatiere;

  const Matiere({
    required this.codMat,
    required this.intMat,
    required this.description,
    this.typeMatiere,
  });

  Map<String, dynamic> toMap() => {
    'intMat': intMat,
    'description': description,
    'typeMatiere': typeMatiere,
  };

  factory Matiere.fromMap(Map<String, dynamic> map) => Matiere(
    codMat: _asInt(map['codMat']) ?? 0,
    intMat: map['intMat']?.toString() ?? '',
    description: map['description']?.toString() ?? '',
    typeMatiere: (map['typeMatiere'] ?? map['type_matiere'])?.toString(),
  );

  static int? _asInt(dynamic value) => value is int
      ? value
      : value is num
      ? value.toInt()
      : int.tryParse(value?.toString() ?? '');
}
