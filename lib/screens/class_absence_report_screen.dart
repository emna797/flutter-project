import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../models/etudiant.dart';
import '../models/matiere.dart';
import '../services/api_service.dart';

class ClassAbsenceReportScreen extends StatefulWidget {
  const ClassAbsenceReportScreen({super.key});

  @override
  State<ClassAbsenceReportScreen> createState() =>
      _ClassAbsenceReportScreenState();
}

class _ClassAbsenceReportScreenState extends State<ClassAbsenceReportScreen> {
  List<Classe> classes = [];
  List<Etudiant> etudiants = [];
  List<Matiere> matieres = [];
  List<Map<String, dynamic>> matieresClasse = [];
  List<Map<String, dynamic>> resultat = [];

  int? classeChoisie;
  int? matiereChoisie;
  DateTime dateChoisie = DateTime.now();
  bool chargement = true;
  bool rechercheFaite = false;

  @override
  void initState() {
    super.initState();
    chargerClassesEtMatieres();
  }

  Future<void> chargerClassesEtMatieres() async {
    try {
      classes = await ApiService.getClasses();
      matieres = await ApiService.getMatieres();
    } catch (erreur) {
      afficherMessage('Erreur de chargement : $erreur');
    }
    if (mounted) setState(() => chargement = false);
  }

  Future<void> choisirClasse(int? id) async {
    setState(() {
      classeChoisie = id;
      matiereChoisie = null;
      etudiants = [];
      matieresClasse = [];
      resultat = [];
      rechercheFaite = false;
    });
    if (id == null) return;

    try {
      etudiants = await ApiService.getEtudiantsByClasse(id);
      matieresClasse = await ApiService.getClassMatieres(id);
      if (mounted) setState(() {});
    } catch (erreur) {
      afficherMessage('Erreur de chargement des étudiants : $erreur');
    }
  }

  Future<void> afficherAbsences() async {
    if (classeChoisie == null || matiereChoisie == null) {
      afficherMessage('Choisissez une classe et une matière.');
      return;
    }

    try {
      final absences = await ApiService.getAbsences();
      final totaux = <int, double>{};

      for (final absence in absences) {
        bool etudiantDansLaClasse = false;

        for (final etudiant in etudiants) {
          if (etudiant.id == absence.etudiantId) {
            etudiantDansLaClasse = true;
            break;
          }
        }

        bool memeDate =
            absence.dateA.year == dateChoisie.year &&
            absence.dateA.month == dateChoisie.month &&
            absence.dateA.day == dateChoisie.day;

        if (etudiantDansLaClasse &&
            absence.codMat == matiereChoisie &&
            memeDate) {
          int idEtudiant = absence.etudiantId;
          if (totaux.containsKey(idEtudiant)) {
            totaux[idEtudiant] = totaux[idEtudiant]! + absence.nha;
          } else {
            totaux[idEtudiant] = absence.nha;
          }
        }
      }

      resultat = [];
      for (final etudiant in etudiants) {
        if (etudiant.id != null && totaux.containsKey(etudiant.id)) {
          resultat.add({
            'nom': etudiant.nom,
            'prenom': etudiant.prenom,
            'nha': totaux[etudiant.id],
          });
        }
      }

      if (mounted) {
        setState(() => rechercheFaite = true);
      }
    } catch (erreur) {
      afficherMessage('Erreur pendant la recherche : $erreur');
    }
  }

  Future<void> choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: dateChoisie,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        dateChoisie = date;
        rechercheFaite = false;
      });
    }
  }

  void afficherMessage(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  String dateEnTexte(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';

  @override
  Widget build(BuildContext context) {
    if (chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<int>(
          value: classeChoisie,
          decoration: const InputDecoration(labelText: 'Classe'),
          items: classes.map((classe) {
            return DropdownMenuItem<int>(
              value: classe.codClass,
              child: Text(classe.nomClass),
            );
          }).toList(),
          onChanged: choisirClasse,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          value: matiereChoisie,
          decoration: const InputDecoration(labelText: 'Matière'),
          items: matieres
              .where((matiere) {
                return matieresClasse.any(
                  (ligne) =>
                      ligne['codMat'].toString() == matiere.codMat.toString(),
                );
              })
              .map((matiere) {
                return DropdownMenuItem<int>(
                  value: matiere.codMat,
                  child: Text(matiere.intMat),
                );
              })
              .toList(),
          onChanged: (id) => setState(() {
            matiereChoisie = id;
            rechercheFaite = false;
          }),
        ),
        TextButton.icon(
          onPressed: choisirDate,
          icon: const Icon(Icons.calendar_month),
          label: Text('Date : ${dateEnTexte(dateChoisie)}'),
        ),
        FilledButton(
          onPressed: afficherAbsences,
          child: const Text('Afficher les absences'),
        ),
        if (rechercheFaite) ...[
          const SizedBox(height: 16),
          Text('CHSM : ${chsmChoisi()} heures'),
          Text('Résultat du ${dateEnTexte(dateChoisie)}'),
          if (resultat.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucune absence trouvée.'),
            )
          else
            DataTable(
              columns: const [
                DataColumn(label: Text('Nom')),
                DataColumn(label: Text('Prénom')),
                DataColumn(label: Text('NHA (heures)')),
              ],
              rows: resultat.map((ligne) {
                return DataRow(
                  cells: [
                    DataCell(Text(ligne['nom'].toString())),
                    DataCell(Text(ligne['prenom'].toString())),
                    DataCell(Text(ligne['nha'].toString())),
                  ],
                );
              }).toList(),
            ),
        ],
      ],
    );
  }

  String chsmChoisi() {
    for (final ligne in matieresClasse) {
      if (ligne['codMat'].toString() == matiereChoisie.toString()) {
        return (ligne['chsm'] ?? '—').toString();
      }
    }
    return '—';
  }
}
