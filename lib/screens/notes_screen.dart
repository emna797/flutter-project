import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../models/departement.dart';
import '../models/etudiant.dart';
import '../models/matiere.dart';
import '../services/api_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Departement> departments = [];
  List<Classe> classes = [];
  List<Etudiant> students = [];
  List<Matiere> subjects = [];
  List<Map<String, dynamic>> notes = [], coefficients = [];
  int? departmentId, classId, studentId;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final data = await Future.wait([
        ApiService.getDepartements(),
        ApiService.getMatieres(),
        ApiService.getNotes(),
      ]);
      departments = data[0] as List<Departement>;
      subjects = data[1] as List<Matiere>;
      notes = data[2] as List<Map<String, dynamic>>;
    } catch (e) {
      _showError('$e');
    }
    if (mounted) setState(() => loading = false);
  }

  void _showError(String message) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _department(int? id) async {
    setState(() {
      departmentId = id;
      classId = null;
      studentId = null;
      classes = [];
      students = [];
      coefficients = [];
    });
    if (id == null) return;
    try {
      final values = await ApiService.getClassesByDepartement(id);
      if (mounted && departmentId == id) setState(() => classes = values);
    } catch (e) {
      _showError('$e');
    }
  }

  Future<void> _class(int? id) async {
    setState(() {
      classId = id;
      studentId = null;
      students = [];
      coefficients = [];
    });
    if (id == null) return;
    try {
      final values = await Future.wait([
        ApiService.getEtudiantsByClasse(id),
        ApiService.getClassMatieres(id),
      ]);
      if (mounted && classId == id)
        setState(() {
          students = values[0] as List<Etudiant>;
          coefficients = values[1] as List<Map<String, dynamic>>;
        });
    } catch (e) {
      _showError('$e');
    }
  }

  double? _score(Map<String, dynamic> note, String key) =>
      (note[key] as num?)?.toDouble();
  String _fmt(double? n) => n == null
      ? '—'
      : n == n.roundToDouble()
      ? n.toInt().toString()
      : n.toString();

  List<Map<String, dynamic>> get studentNotes =>
      notes.where((n) => _asInt(n['etudiantId']) == studentId).toList();
  int? _asInt(dynamic value) =>
      value is num ? value.toInt() : int.tryParse('$value');
  double _coef(int subjectId) {
    final item = coefficients
        .where((e) => _asInt(e['codMat']) == subjectId)
        .firstOrNull;
    return (item?['coef'] as num?)?.toDouble() ?? 1;
  }

  Future<void> _editNote(Matiere subject, Map<String, dynamic>? current) async {
    final isTp = subject.typeMatiere == 'TP';
    if (!isTp && subject.typeMatiere != 'COURS') {
      _showError('Le type de ${subject.intMat} doit être renseigné dans la base.');
      return;
    }
    final keys = isTp ? ['tp1', 'tp2'] : ['ds', 'examen'];
    final controllers = {
      for (final key in keys)
        key: TextEditingController(text: current?[key]?.toString() ?? ''),
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Notes · ${subject.intMat}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: controllers.entries
                .map(
                  (e) => TextField(
                    controller: e.value,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: e.key.toUpperCase()),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (ok != true || studentId == null) return;
    final body = <String, dynamic>{
      'etudiantId': studentId,
      'codMat': subject.codMat,
    };
    for (final e in controllers.entries) {
      body[e.key] = double.tryParse(e.value.text.replaceAll(',', '.'));
    }
    try {
      // JpaRepository.save crée ou met à jour la clé composite existante.
      await ApiService.saveNote(body);
      notes = await ApiService.getNotes();
      if (mounted) setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Notes enregistrées.')));
      }
    } catch (e) {
      _showError('Enregistrement impossible : $e');
    }
  }

  Future<void> _deleteNote(Map<String, dynamic> note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette note ?'),
        content: const Text(
          'La note de cette matière sera supprimée pour cet étudiant.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final sid = _asInt(note['etudiantId']), mid = _asInt(note['codMat']);
    if (sid == null || mid == null) return;
    try {
      await ApiService.deleteNote(sid, mid);
      notes = await ApiService.getNotes();
      if (mounted) setState(() {});
    } catch (e) {
      _showError('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final student = students.where((s) => s.id == studentId).firstOrNull;
    final department = departments
        .where((d) => d.codDept == departmentId)
        .firstOrNull;
    final clazz = classes.where((c) => c.codClass == classId).firstOrNull;
    final classSubjectIds = coefficients
        .map((e) => _asInt(e['codMat']))
        .whereType<int>()
        .toSet();
    final rows = <DataRow>[];
    double weighted = 0, weightTotal = 0;
    for (final subject in subjects.where(
      (subject) => classSubjectIds.contains(subject.codMat),
    )) {
      final note = studentNotes
          .where((n) => _asInt(n['codMat']) == subject.codMat)
          .firstOrNull;
      final tp1 = note == null ? null : _score(note, 'tp1'),
          tp2 = note == null ? null : _score(note, 'tp2');
      final ds = note == null ? null : _score(note, 'ds'),
          exam = note == null ? null : _score(note, 'examen');
      // A subject with TP grades uses TP1/TP2; otherwise it is a course and
      // uses DS/Exam. This follows the workshop rule without a TP flag in API.
      final isTp = subject.typeMatiere == 'TP';
      final first = isTp ? tp1 : ds;
      final second = isTp ? tp2 : exam;
      final average = first == null || second == null
          ? null
          : (first + second) / 2;
      final coef = _coef(subject.codMat);
      if (average != null) {
        weighted += average * coef;
        weightTotal += coef;
      }
      rows.add(
        DataRow(
          cells: [
            DataCell(Text(subject.intMat)),
            DataCell(Text(subject.typeMatiere ?? '—')),
            DataCell(Text(isTp ? _fmt(tp1) : '—')),
            DataCell(Text(isTp ? _fmt(tp2) : '—')),
            DataCell(Text(isTp ? '—' : _fmt(ds))),
            DataCell(Text(isTp ? '—' : _fmt(exam))),
            DataCell(Text(_fmt(average))),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Modifier',
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editNote(subject, note),
                  ),
                  if (note != null)
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _deleteNote(note),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _dropdown<int>(
            'Département',
            departmentId,
            departments
                .where((d) => d.codDept != null)
                .map(
                  (d) => DropdownMenuItem(
                    value: d.codDept!,
                    child: Text(d.nomDept),
                  ),
                )
                .toList(),
            _department,
          ),
          const SizedBox(height: 12),
          _dropdown<int>(
            'Classe',
            classId,
            classes
                .where((c) => c.codClass != null)
                .map(
                  (c) => DropdownMenuItem(
                    value: c.codClass!,
                    child: Text(c.nomClass),
                  ),
                )
                .toList(),
            _class,
          ),
          const SizedBox(height: 12),
          _dropdown<int>(
            'Étudiant',
            studentId,
            students
                .where((s) => s.id != null)
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id!,
                    child: Text('${s.nom} ${s.prenom}'),
                  ),
                )
                .toList(),
            (id) => setState(() => studentId = id),
          ),
          if (student != null) ...[
            Card(
              margin: const EdgeInsets.symmetric(vertical: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Classe : ${clazz?.nomClass ?? "—"}\nDépartement : ${department?.nomDept ?? "—"}\nIdentifiant étudiant : ${student.id}\nNom : ${student.nom}\nPrénom : ${student.prenom}',
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Matière')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('TP1')),
                  DataColumn(label: Text('TP2')),
                  DataColumn(label: Text('DS')),
                  DataColumn(label: Text('Examen')),
                  DataColumn(label: Text('Moyenne')),
                  DataColumn(label: Text('Action')),
                ],
                rows: rows,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Moyenne générale pondérée : ${weightTotal == 0 ? "—" : _fmt(weighted / weightTotal)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _dropdown<T>(
    String label,
    T? value,
    List<DropdownMenuItem<T>> items,
    ValueChanged<T?> changed,
  ) => DropdownButtonFormField<T>(
    initialValue: value,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    items: items,
    onChanged: changed,
  );
}
