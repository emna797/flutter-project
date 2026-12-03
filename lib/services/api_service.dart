import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/absence.dart';
import '../models/classe.dart';
import '../models/departement.dart';
import '../models/etudiant.dart';
import '../models/formation.dart';
import '../models/matiere.dart';

/// Routes confirmées dans les @RequestMapping des contrôleurs Spring.
class ApiService {
  static const _headers = {'Content-Type': 'application/json'};

  static Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static dynamic _decode(http.Response response) {
    _check(response);
    if (response.bodyBytes.isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  static List<dynamic> _list(http.Response response) =>
      (_decode(response) as List<dynamic>?) ?? <dynamic>[];

  static void _check(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Erreur ${response.statusCode} : ${response.body}');
    }
  }

  static Future<List<Departement>> getDepartements() async =>
      _list(await http.get(_uri('/api/departements')))
          .map((e) => Departement.fromMap(e))
          .toList();

  static Future<void> saveDepartement(Departement d) async {
    final id = d.codDept;
    final response = id == null
        ? await http.post(
            _uri('/api/departements'),
            headers: _headers,
            body: jsonEncode(d.toMap()),
          )
        : await http.put(
            _uri('/api/departements/$id'),
            headers: _headers,
            body: jsonEncode(d.toMap()),
          );
    _check(response);
  }

  static Future<void> deleteDepartement(int id) async =>
      _check(await http.delete(_uri('/api/departements/$id')));

  static Future<List<Classe>> getClasses() async =>
      _list(await http.get(_uri('/api/classes')))
          .map((e) => Classe.fromMap(e))
          .toList();

  static Future<List<Classe>> getClassesByDepartement(int codDept) async =>
      _list(await http.get(_uri('/api/classes/departement/$codDept')))
          .map((e) => Classe.fromMap(e))
          .toList();

  static Future<void> saveClasse(Classe c) async {
    final response = c.codClass == null
        ? await http.post(
            _uri('/api/classes'),
            headers: _headers,
            body: jsonEncode(c.toMap()),
          )
        : await http.put(
            _uri('/api/classes/${c.codClass}'),
            headers: _headers,
            body: jsonEncode(c.toMap()),
          );
    _check(response);
  }

  static Future<void> addClasse(Classe c) => saveClasse(c);
  static Future<void> deleteClasse(int id) async =>
      _check(await http.delete(_uri('/api/classes/$id')));

  static Future<List<Etudiant>> getEtudiants() async =>
      _list(await http.get(_uri('/api/etudiants')))
          .map((e) => Etudiant.fromMap(e))
          .toList();

  static Future<List<Etudiant>> getEtudiantsByClasse(int id) async =>
      _list(await http.get(_uri('/api/etudiants/classe/$id')))
          .map((e) => Etudiant.fromMap(e))
          .toList();

  static Future<void> saveEtudiant(Etudiant e) async {
    final response = e.id == null
        ? await http.post(
            _uri('/api/etudiants'),
            headers: _headers,
            body: jsonEncode(e.toMap()),
          )
        : await http.put(
            _uri('/api/etudiants/${e.id}'),
            headers: _headers,
            body: jsonEncode(e.toMap()),
          );
    _check(response);
  }

  static Future<void> addEtudiant(Etudiant e) => saveEtudiant(e);
  static Future<void> deleteEtudiant(int id) async =>
      _check(await http.delete(_uri('/api/etudiants/$id')));

  static Future<List<Matiere>> getMatieres() async =>
      _list(await http.get(_uri('/matieres')))
          .map((e) => Matiere.fromMap(e))
          .toList();

  static Future<void> saveMatiere(Matiere m) async {
    final response = m.codMat == 0
        ? await http.post(
            _uri('/matieres'),
            headers: _headers,
            body: jsonEncode(m.toMap()),
          )
        : await http.put(
            _uri('/matieres/${m.codMat}'),
            headers: _headers,
            body: jsonEncode(m.toMap()),
          );
    _check(response);
  }

  static Future<void> deleteMatiere(int id) async =>
      _check(await http.delete(_uri('/matieres/$id')));

  static Future<List<Absence>> getAbsences() async =>
      _list(await http.get(_uri('/absences')))
          .map((e) => Absence.fromMap(e))
          .toList();

  static Future<List<Absence>> getAbsencesByEtudiant(int id) async =>
      (await getAbsences()).where((a) => a.etudiantId == id).toList();

  static Future<void> addAbsence(Absence a) async => _check(
    await http.post(
      _uri('/absences'),
      headers: _headers,
      body: jsonEncode(a.toMap()),
    ),
  );

  static Future<void> updateAbsence(Absence a) async => _check(
    await http.put(
      _uri('/absences/${a.idAbsence}'),
      headers: _headers,
      body: jsonEncode(a.toMap()),
    ),
  );

  static Future<void> deleteAbsence(int id) async =>
      _check(await http.delete(_uri('/absences/$id')));

  static Future<List<Formation>> getFormations() async =>
      _list(await http.get(_uri('/api/formations')))
          .map((e) => Formation.fromMap(e))
          .toList();

  static Future<void> addFormation(Formation f) async => _check(
    await http.post(
      _uri('/api/formations'),
      headers: _headers,
      body: jsonEncode(f.toMap()),
    ),
  );
  static Future<void> deleteFormation(int id) async =>
      _check(await http.delete(_uri('/api/formations/$id')));

  static Future<List<Map<String, dynamic>>> getNotes() async =>
      _list(await http.get(_uri('/notes'))).cast<Map<String, dynamic>>();

  static Future<void> saveNote(Map<String, dynamic> note) async => _check(
    await http.post(_uri('/notes'), headers: _headers, body: jsonEncode(note)),
  );

  // Note est identifiée par (etudiantId, codMat), sans endpoint PUT.
  static Future<void> deleteNote(int studentId, int subjectId) async =>
      _check(await http.delete(_uri('/notes/$studentId/$subjectId')));

  static Future<List<Map<String, dynamic>>> getClassMatieres(
    int classId,
  ) async =>
      _list(await http.get(_uri('/api/classmat/classe/$classId')))
          .cast<Map<String, dynamic>>();

  static Future<http.Response> login(String email, String password) async =>
      http.post(
        _uri('/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      );

  static Future<http.Response> register(String email, String password) async =>
      http.post(
        _uri('/register'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      );
}
