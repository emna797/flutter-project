import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/absence.dart';
import '../models/classe.dart';
import '../models/departement.dart';
import '../models/etudiant.dart';
import '../models/matiere.dart';
import '../services/api_service.dart';

class AbsenceReportsScreen extends StatefulWidget {
  const AbsenceReportsScreen({super.key, required this.graphMode});
  final bool graphMode;

  @override
  State<AbsenceReportsScreen> createState() => _AbsenceReportsScreenState();
}

class _AbsenceReportsScreenState extends State<AbsenceReportsScreen> {
  List<Departement> departments = [];
  List<Classe> classes = [];
  List<Etudiant> students = [];
  List<Matiere> subjects = [];
  List<Absence> absences = [];
  int? departmentId, classId, studentId;
  bool loading = true, calculated = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([
        ApiService.getDepartements(),
        ApiService.getMatieres(),
      ]);
      departments = values[0] as List<Departement>;
      subjects = values[1] as List<Matiere>;
    } catch (e) {
      _message('$e');
    }
    if (mounted) setState(() => loading = false);
  }

  void _message(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _chooseDepartment(int? id) async {
    setState(() {
      departmentId = id;
      classId = null;
      studentId = null;
      classes = [];
      students = [];
      absences = [];
      calculated = false;
    });
    if (id == null) return;
    try {
      final data = await ApiService.getClassesByDepartement(id);
      if (mounted && departmentId == id) setState(() => classes = data);
    } catch (e) {
      _message('$e');
    }
  }

  Future<void> _chooseClass(int? id) async {
    setState(() {
      classId = id;
      studentId = null;
      students = [];
      absences = [];
      calculated = false;
    });
    if (id == null) return;
    try {
      final data = await ApiService.getEtudiantsByClasse(id);
      if (mounted && classId == id) setState(() => students = data);
    } catch (e) {
      _message('$e');
    }
  }

  Future<void> _chooseStudent(int? id) async {
    setState(() {
      studentId = id;
      absences = [];
      calculated = false;
    });
    if (id == null) return;
    try {
      final data = await ApiService.getAbsencesByEtudiant(id);
      if (mounted && studentId == id) setState(() => absences = data);
    } catch (e) {
      _message('$e');
    }
  }

  Map<String, double> get totals {
    final result = <String, double>{};
    for (final absence in absences) {
      final subject = subjects
          .where((s) => s.codMat == absence.codMat)
          .firstOrNull;
      final label = subject?.intMat ?? '${absence.codMat}';
      result[label] = (result[label] ?? 0) + absence.nha;
    }
    return result;
  }

  String _number(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final student = students.where((s) => s.id == studentId).firstOrNull;
    final clazz = classes.where((c) => c.codClass == classId).firstOrNull;
    final department = departments
        .where((d) => d.codDept == departmentId)
        .firstOrNull;
    final summary = totals;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _drop<int>(
            'Département',
            departmentId,
            departments
                .map(
                  (d) => DropdownMenuItem(
                    value: d.codDept,
                    child: Text(d.nomDept),
                  ),
                )
                .toList(),
            _chooseDepartment,
          ),
          const SizedBox(height: 12),
          _drop<int>(
            'Classe',
            classId,
            classes
                .map(
                  (c) => DropdownMenuItem(
                    value: c.codClass,
                    child: Text(c.nomClass),
                  ),
                )
                .toList(),
            _chooseClass,
          ),
          const SizedBox(height: 12),
          _drop<int>(
            'Étudiant',
            studentId,
            students
                .where((s) => s.id != null)
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text('${s.nom} ${s.prenom}'),
                  ),
                )
                .toList(),
            _chooseStudent,
          ),
          if (student != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Classe : ${clazz?.nomClass ?? "—"}\nDépartement : ${department?.nomDept ?? "—"}\nIdentifiant : ${student.id}\nNom : ${student.nom}\nPrénom : ${student.prenom}',
                ),
              ),
            ),
            if (!widget.graphMode) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => setState(() => calculated = true),
                icon: const Icon(Icons.calculate),
                label: const Text('Calculer'),
              ),
              if (calculated) DataTable(
                columns: const [
                  DataColumn(label: Text('CodMat')),
                  DataColumn(label: Text('Total NHA'), numeric: true),
                ],
                rows: summary.entries
                    .map(
                      (e) => DataRow(
                        cells: [
                          DataCell(Text(e.key)),
                          DataCell(Text(_number(e.value))),
                        ],
                      ),
                    )
                    .toList(),
              ),
              if (calculated)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Total des absences / semestre : ${_number(summary.values.fold<double>(0, (a, b) => a + b))} h',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
            ] else if (summary.isNotEmpty) ...[
              const SizedBox(height: 24),
              SizedBox(
                height: 300,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            final labels = summary.keys.toList();
                            return i >= 0 && i < labels.length
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      labels[i],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  )
                                : const SizedBox.shrink();
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 36,
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        color: Colors.deepPurple,
                        spots: summary.values
                            .toList()
                            .asMap()
                            .entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value))
                            .toList(),
                        dotData: const FlDotData(show: true),
                      ),
                    ],
                  ),
                ),
              ),
            ] else
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Aucune absence à représenter.'),
              ),
          ],
        ],
      ),
    );
  }

  Widget _drop<T>(
    String label,
    T? value,
    List<DropdownMenuItem<T>> items,
    ValueChanged<T?> onChanged,
  ) => DropdownButtonFormField<T>(
    initialValue: value,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    items: items,
    onChanged: onChanged,
  );
}
