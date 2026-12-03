import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../models/departement.dart';
import '../services/api_service.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});
  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  List<Classe> classes = [];
  List<Departement> departments = [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _error(Object e) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([
        ApiService.getClasses(),
        ApiService.getDepartements(),
      ]);
      classes = values[0] as List<Classe>;
      departments = values[1] as List<Departement>;
    } catch (e) {
      _error(e);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _form({Classe? initial}) async {
    final name = TextEditingController(text: initial?.nomClass ?? '');
    final count = TextEditingController(text: '${initial?.nbreEtud ?? 0}');
    int? departmentId = initial?.codDept;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(
            initial == null ? 'Nouvelle classe' : 'Modifier la classe',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la classe',
                  ),
                ),
                TextField(
                  controller: count,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Nombre d'étudiants",
                  ),
                ),
                DropdownButtonFormField<int>(
                  initialValue: departmentId,
                  decoration: const InputDecoration(labelText: 'Département'),
                  items: departments
                      .where((d) => d.codDept != null)
                      .map(
                        (d) => DropdownMenuItem(
                          value: d.codDept!,
                          child: Text(d.nomDept),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => refresh(() => departmentId = v),
                ),
              ],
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
      ),
    );
    if (saved != true || name.text.trim().isEmpty || departmentId == null)
      return;
    try {
      await ApiService.saveClasse(
        Classe(
          codClass: initial?.codClass,
          nomClass: name.text.trim(),
          nbreEtud: int.tryParse(count.text) ?? 0,
          codDept: departmentId,
        ),
      );
      await _load();
    } catch (e) {
      _error(e);
    }
  }

  Future<void> _delete(Classe c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette classe ?'),
        content: const Text(
          'La suppression peut être refusée si des étudiants y sont liés.',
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
    if (ok != true || c.codClass == null) return;
    try {
      await ApiService.deleteClasse(c.codClass!);
      await _load();
    } catch (e) {
      _error(e);
    }
  }

  String _departmentName(int? id) =>
      departments.where((d) => d.codDept == id).firstOrNull?.nomDept ??
      'Département non défini';
  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton(
      onPressed: () => _form(),
      child: const Icon(Icons.add),
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : classes.isEmpty
        ? const Center(child: Text('Aucune classe'))
        : ListView.separated(
            itemCount: classes.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final c = classes[i];
              return ListTile(
                leading: const Icon(Icons.groups, color: Colors.purple),
                title: Text(c.nomClass),
                subtitle: Text(
                  '${c.nbreEtud} étudiants · ${_departmentName(c.codDept)}',
                ),
                onTap: () => _form(initial: c),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _delete(c),
                ),
              );
            },
          ),
  );
}
