import 'package:flutter/material.dart';

import '../models/departement.dart';
import '../models/matiere.dart';
import '../services/api_service.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.subjects});
  final bool subjects;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List<Departement> departments = [];
  List<Matiere> subjects = [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      if (widget.subjects) {
        subjects = await ApiService.getMatieres();
      } else {
        departments = await ApiService.getDepartements();
      }
    } catch (e) {
      _error('$e');
    }
    if (mounted) setState(() => loading = false);
  }

  void _error(String message) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _form({Departement? department, Matiere? subject}) async {
    final name = TextEditingController(
      text: department?.nomDept ?? subject?.intMat ?? '',
    );
    final description = TextEditingController(text: subject?.description ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '${department == null && subject == null ? 'Ajouter' : 'Modifier'} ${widget.subjects ? 'une matière' : 'un département'}',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: widget.subjects ? 'Intitulé' : 'Nom',
              ),
            ),
            if (widget.subjects)
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
          ],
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
    if (ok != true || name.text.trim().isEmpty) return;
    try {
      if (widget.subjects) {
        await ApiService.saveMatiere(
          Matiere(
            codMat: subject?.codMat ?? 0,
            intMat: name.text.trim(),
            description: description.text.trim(),
          ),
        );
      } else {
        await ApiService.saveDepartement(
          Departement(codDept: department?.codDept, nomDept: name.text.trim()),
        );
      }
      await _load();
    } catch (e) {
      _error('Enregistrement impossible : $e');
    }
  }

  Future<void> _delete(int id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text(
          'Cette suppression peut être refusée si des données sont liées.',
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
    if (yes != true) return;
    try {
      if (widget.subjects) {
        await ApiService.deleteMatiere(id);
      } else {
        await ApiService.deleteDepartement(id);
      }
      await _load();
    } catch (e) {
      _error('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.subjects ? subjects : <Object>[...departments];
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _form(),
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: rows.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final row = rows[i];
                final isSubject = row is Matiere;
                final title = switch (row) {
                  Matiere m => m.intMat,
                  Departement d => d.nomDept,
                  _ => '',
                };
                final id = switch (row) {
                  Matiere m => m.codMat,
                  Departement d => d.codDept,
                  _ => null,
                };
                final subtitle = switch (row) {
                  Matiere m => m.description,
                  _ => 'Département',
                };
                return ListTile(
                  leading: Icon(isSubject ? Icons.menu_book : Icons.apartment),
                  title: Text(title),
                  subtitle: Text(subtitle),
                  onTap: () => switch (row) {
                    Matiere m => _form(subject: m),
                    Departement d => _form(department: d),
                    _ => null,
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: id == null ? null : () => _delete(id),
                  ),
                );
              },
            ),
    );
  }
}
