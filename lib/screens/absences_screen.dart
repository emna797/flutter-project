import 'package:flutter/material.dart';

import '../models/absence.dart';
import '../models/classe.dart';
import '../models/departement.dart';
import '../models/etudiant.dart';
import '../models/matiere.dart';
import '../services/api_service.dart';

class AbsencesScreen extends StatefulWidget {
  const AbsencesScreen({super.key});

  @override
  State<AbsencesScreen> createState() => _AbsencesScreenState();
}

class _AbsencesScreenState extends State<AbsencesScreen> {
  List<Departement> departements = [];
  List<Classe> classes = [];
  List<Etudiant> etudiants = [];
  List<Matiere> matieres = [];
  List<Absence> absences = [];

  int? selectedDept;
  int? selectedClass;
  int? selectedStudent;
  int? selectedAbsence;
  bool loading = true;

  Etudiant? get currentStudent {
    for (final student in etudiants) {
      if (student.id == selectedStudent) return student;
    }
    return null;
  }

  Absence? get currentAbsence {
    for (final absence in absences) {
      if (absence.idAbsence == selectedAbsence) return absence;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$error'), backgroundColor: Colors.red),
    );
  }

  Future<void> _loadInitialData() async {
    setState(() => loading = true);
    try {
      final results = await Future.wait([
        ApiService.getDepartements(),
        ApiService.getMatieres(),
      ]);
      departements = results[0] as List<Departement>;
      matieres = results[1] as List<Matiere>;
    } catch (error) {
      _showError(error);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _selectDepartement(int? id) async {
    setState(() {
      selectedDept = id;
      selectedClass = null;
      selectedStudent = null;
      selectedAbsence = null;
      classes = [];
      etudiants = [];
      absences = [];
    });
    if (id == null) return;
    try {
      final result = await ApiService.getClassesByDepartement(id);
      if (!mounted || selectedDept != id) return;
      setState(() => classes = result);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _selectClasse(int? id) async {
    setState(() {
      selectedClass = id;
      selectedStudent = null;
      selectedAbsence = null;
      etudiants = [];
      absences = [];
    });
    if (id == null) return;
    try {
      final result = await ApiService.getEtudiantsByClasse(id);
      if (!mounted || selectedClass != id) return;
      setState(() => etudiants = result);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _selectEtudiant(int? id) async {
    setState(() {
      selectedStudent = id;
      selectedAbsence = null;
      absences = [];
    });
    if (id == null) return;
    try {
      final result = await ApiService.getAbsencesByEtudiant(id);
      if (!mounted || selectedStudent != id) return;
      setState(() => absences = result);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _openAbsenceForm({Absence? absence}) async {
    final studentId = selectedStudent;
    if (studentId == null || matieres.isEmpty) {
      _showError(
        'Sélectionnez un étudiant et vérifiez les matières disponibles.',
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final hoursController = TextEditingController(
      text: absence == null ? '' : _formatNumber(absence.nha),
    );
    var subjectId = absence?.codMat ?? matieres.first.codMat;
    var date = absence?.dateA ?? DateTime.now();

    final result = await showDialog<Absence>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            absence == null ? 'Ajouter une absence' : 'Modifier une absence',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: subjectId,
                    decoration: const InputDecoration(labelText: 'Matière'),
                    items: matieres
                        .map(
                          (subject) => DropdownMenuItem<int>(
                            value: subject.codMat,
                            child: Text(
                              '${subject.intMat} (${subject.codMat})',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null)
                        setDialogState(() => subjectId = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      icon: const Icon(Icons.calendar_month),
                      label: Text('Date : ${_formatDate(date)}'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setDialogState(() => date = picked);
                        }
                      },
                    ),
                  ),
                  TextFormField(
                    controller: hoursController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Nombre d’heures',
                    ),
                    validator: (value) {
                      final parsed = double.tryParse(
                        (value ?? '').replaceAll(',', '.'),
                      );
                      if (parsed == null || parsed <= 0) {
                        return 'Saisissez un nombre d’heures positif';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  dialogContext,
                  Absence(
                    idAbsence: absence?.idAbsence,
                    codMat: subjectId,
                    etudiantId: studentId,
                    dateA: DateTime(date.year, date.month, date.day),
                    nha: double.parse(
                      hoursController.text.replaceAll(',', '.'),
                    ),
                  ),
                );
              },
              child: Text(absence == null ? 'Ajouter' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    );

    if (result == null) return;
    try {
      if (absence == null) {
        await ApiService.addAbsence(result);
      } else {
        await ApiService.updateAbsence(result);
      }
      await _selectEtudiant(studentId);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _deleteSelected() async {
    final id = selectedAbsence;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer l’absence ?'),
        content: const Text('Cette action supprimera l’absence sélectionnée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ApiService.deleteAbsence(id);
      if (selectedStudent != null) await _selectEtudiant(selectedStudent);
    } catch (error) {
      _showError(error);
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';

  String _formatNumber(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  String _matiereLabel(int codMat) {
    for (final matiere in matieres) {
      if (matiere.codMat == codMat) return matiere.intMat;
    }
    return codMat.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    final student = currentStudent;
    final selected = currentAbsence;

    return Scaffold(
      floatingActionButton: selectedStudent == null
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              onPressed: () => _openAbsenceForm(),
              child: const Icon(Icons.add),
            ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _dropdown<int>(
            label: 'Département',
            value: selectedDept,
            items: departements
                .map(
                  (d) => DropdownMenuItem(
                    value: d.codDept,
                    child: Text(d.nomDept),
                  ),
                )
                .toList(),
            onChanged: _selectDepartement,
          ),
          const SizedBox(height: 12),
          _dropdown<int>(
            label: 'Classe',
            value: selectedClass,
            items: classes
                .map(
                  (c) => DropdownMenuItem(
                    value: c.codClass,
                    child: Text(c.nomClass),
                  ),
                )
                .toList(),
            onChanged: _selectClasse,
          ),
          const SizedBox(height: 12),
          _dropdown<int>(
            label: 'Étudiant',
            value: selectedStudent,
            items: etudiants
                .where((e) => e.id != null)
                .map(
                  (e) => DropdownMenuItem(
                    value: e.id!,
                    child: Text('${e.nom} ${e.prenom}'),
                  ),
                )
                .toList(),
            onChanged: _selectEtudiant,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: ValueKey('nom-${student?.id}'),
                  initialValue: student?.nom ?? '',
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: ValueKey('prenom-${student?.id}'),
                  initialValue: student?.prenom ?? '',
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Prénom'),
                ),
              ),
            ],
          ),
          if (student?.id != null) ...[
            const SizedBox(height: 8),
            Text('Identifiant étudiant : ${student!.id}'),
          ],
          const SizedBox(height: 16),
          if (selectedStudent != null) ...[
            Text('Absences', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (absences.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('Aucune absence enregistrée.')),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('DateA')),
                    DataColumn(label: Text('CodMat')),
                    DataColumn(label: Text('NHA'), numeric: true),
                  ],
                  rows: absences
                      .map(
                        (absence) => DataRow(
                          selected: selectedAbsence == absence.idAbsence,
                          onSelectChanged: (_) => setState(
                            () => selectedAbsence = absence.idAbsence,
                          ),
                          cells: [
                            DataCell(
                              Text(_formatDate(absence.dateA.toLocal())),
                            ),
                            DataCell(Text(_matiereLabel(absence.codMat))),
                            DataCell(Text(_formatNumber(absence.nha))),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            if (selected != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _openAbsenceForm(absence: selected),
                    icon: const Icon(Icons.edit),
                    label: const Text('Modifier'),
                  ),
                  TextButton.icon(
                    onPressed: _deleteSelected,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text('Supprimer'),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) => DropdownButtonFormField<T>(
    initialValue: value,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    hint: Text('Sélectionner $label'),
    items: items,
    onChanged: onChanged,
  );
}
