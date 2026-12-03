import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../models/etudiant.dart';
import '../services/api_service.dart';

class ClassEnrollmentReportScreen extends StatefulWidget {
  const ClassEnrollmentReportScreen({super.key});

  @override
  State<ClassEnrollmentReportScreen> createState() =>
      _ClassEnrollmentReportScreenState();
}

class _ClassEnrollmentReportScreenState
    extends State<ClassEnrollmentReportScreen> {
  List<Classe> classes = [];
  List<Etudiant> etudiants = [];
  bool chargement = true;

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  Future<void> chargerDonnees() async {
    try {
      classes = await ApiService.getClasses();
      etudiants = await ApiService.getEtudiants();
    } catch (erreur) {
      afficherMessage('Erreur de chargement : $erreur');
    }
    if (mounted) setState(() => chargement = false);
  }

  int compterEtudiants(Classe classe) {
    int nombre = 0;
    for (final etudiant in etudiants) {
      if (etudiant.codClass == classe.codClass) {
        nombre++;
      }
    }
    return nombre;
  }

  int trouverMaximum() {
    int maximum = 0;
    for (final classe in classes) {
      int nombre = compterEtudiants(classe);
      if (nombre > maximum) {
        maximum = nombre;
      }
    }
    return maximum;
  }

  Future<void> mettreAJourClasse(Classe classe) async {
    int nombre = compterEtudiants(classe);
    Classe classeModifiee = Classe(
      codClass: classe.codClass,
      nomClass: classe.nomClass,
      codDept: classe.codDept,
      nbreEtud: nombre,
    );

    try {
      await ApiService.saveClasse(classeModifiee);
      if (!mounted) return;
      setState(() => classe.nbreEtud = nombre);
      afficherMessage('Effectif mis à jour : $nombre étudiant(s).');
    } catch (erreur) {
      afficherMessage('Erreur de mise à jour : $erreur');
    }
  }

  void afficherMessage(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  @override
  Widget build(BuildContext context) {
    if (chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    int maximum = trouverMaximum();
    List<Classe> classesAvecMaximum = [];
    for (final classe in classes) {
      if (compterEtudiants(classe) == maximum && maximum > 0) {
        classesAvecMaximum.add(classe);
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Classe qui possède le plus d’étudiants',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (classesAvecMaximum.isEmpty)
          const Text('Aucun étudiant trouvé.')
        else
          Text(
            '${classesAvecMaximum.map((classe) => classe.nomClass).join(', ')} : $maximum étudiant(s)',
          ),
        const SizedBox(height: 20),
        const Text('Appuyez sur Enregistrer pour mettre à jour NbrEtud.'),
        const SizedBox(height: 8),
        ...classes.map((classe) {
          int nombre = compterEtudiants(classe);
          return Card(
            child: ListTile(
              title: Text(classe.nomClass),
              subtitle: Text(
                'Étudiants comptés : $nombre | NbrEtud enregistré : ${classe.nbreEtud}',
              ),
              trailing: IconButton(
                tooltip: 'Enregistrer le nouvel effectif',
                icon: const Icon(Icons.save),
                onPressed: () => mettreAJourClasse(classe),
              ),
            ),
          );
        }),
        TextButton.icon(
          onPressed: () {
            setState(() => chargement = true);
            chargerDonnees();
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Recharger'),
        ),
      ],
    );
  }
}
