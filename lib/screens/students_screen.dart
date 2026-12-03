import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../models/etudiant.dart';
import '../services/api_service.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Classe> classes = [];
  List<Etudiant> students = [];
  int? selectedClass; // null affiche tous les étudiants
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _error(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
  }

  // Charge les classes puis sélectionne la première par défaut
  Future<void> _init() async {
    try {
      classes = await ApiService.getClasses();
      selectedClass = null;
      await _loadStudents();
    } catch (e) {
      _error(e);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _loadStudents() async {
    try {
      if (selectedClass == null) {
        students = await ApiService.getEtudiants();
      } else {
        students = await ApiService.getEtudiantsByClasse(selectedClass!);
      }
    } catch (e) {
      _error(e);
    }
    if (mounted) setState(() {});
  }

  Future<void> _add({Etudiant? initial}) async {
    if (selectedClass == null) return;
    final nom = TextEditingController(text: initial?.nom ?? '');
    final prenom = TextEditingController(text: initial?.prenom ?? '');
    DateTime? date = initial?.dateNais == null
        ? null
        : DateTime.tryParse(initial!.dateNais!);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(
            initial == null ? 'Nouvel étudiant' : 'Modifier étudiant',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nom,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
              TextField(
                controller: prenom,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  date == null
                      ? 'Date de naissance'
                      : date!.toIso8601String().substring(0, 10),
                ),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime(2003),
                    firstDate: DateTime(1980),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setS(() => date = d);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && nom.text.trim().isNotEmpty) {
      try {
        await ApiService.saveEtudiant(
          Etudiant(
            id: initial?.id,
            nom: nom.text.trim(),
            prenom: prenom.text.trim(),
            dateNais: date?.toIso8601String().substring(0, 10),
            codClass: selectedClass,
          ),
        );
        await _loadStudents();
      } catch (e) {
        _error(e);
      }
    }
  }

  Future<void> _delete(Etudiant e) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cet étudiant ?'),
        content: const Text(
          'Les données rattachées peuvent empêcher la suppression.',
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
    if (confirmed != true || e.id == null) return;
    try {
      await ApiService.deleteEtudiant(e.id!);
      await _loadStudents();
    } catch (err) {
      _error(err);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      floatingActionButton: selectedClass == null
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              onPressed: _add,
              child: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('Classe : ', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<int?>(
                    isExpanded: true,
                    value: selectedClass,
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Toutes les classes'),
                      ),
                      ...classes.map(
                        (c) => DropdownMenuItem<int?>(
                          value: c.codClass,
                          child: Text(c.nomClass),
                        ),
                      ),
                    ],
                    onChanged: (v) async {
                      setState(() => selectedClass = v);
                      await _loadStudents();
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: students.isEmpty
                ? const Center(child: Text('Aucun étudiant dans cette classe'))
                : ListView.separated(
                    itemCount: students.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final e = students[i];
                      return ListTile(
                        leading: const Icon(Icons.person, color: Colors.purple),
                        title: Text('${e.nom} ${e.prenom}'),
                        subtitle: Text(e.dateNais ?? ''),
                        onTap: selectedClass == null
                            ? null
                            : () => _add(initial: e),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _delete(e),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
