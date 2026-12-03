import 'package:flutter/material.dart';

import '../models/formation.dart';
import '../services/api_service.dart';

class FormationsScreen extends StatefulWidget {
  const FormationsScreen({super.key});

  @override
  State<FormationsScreen> createState() => _FormationsScreenState();
}

class _FormationsScreenState extends State<FormationsScreen> {
  List<Formation> formations = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _error(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      formations = await ApiService.getFormations();
    } catch (e) {
      _error(e);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _add() async {
    final nom = TextEditingController();
    final duree = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle formation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nom,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: duree,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Durée (heures)'),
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
    );

    if (ok == true && nom.text.trim().isNotEmpty) {
      try {
        await ApiService.addFormation(
          Formation(nom: nom.text.trim(), duree: int.tryParse(duree.text) ?? 0),
        );
        await _load();
      } catch (e) {
        _error(e);
      }
    }
  }

  Future<void> _delete(Formation f) async {
    try {
      await ApiService.deleteFormation(f.id!);
      await _load();
    } catch (e) {
      _error(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : formations.isEmpty
          ? const Center(child: Text('Aucune formation'))
          : ListView.separated(
              itemCount: formations.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final f = formations[i];
                return ListTile(
                  leading: const Icon(Icons.menu_book, color: Colors.purple),
                  title: Text(f.nom),
                  subtitle: Text('${f.duree} h'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _delete(f),
                  ),
                );
              },
            ),
    );
  }
}
