import 'package:flutter/material.dart';

import 'absence_reports_screen.dart';
import 'absences_screen.dart';
import 'catalog_screen.dart';
import 'class_absence_report_screen.dart';
import 'class_enrollment_report_screen.dart';
import 'formations_screen.dart';
import 'groups_screen.dart';
import 'notes_screen.dart';
import 'students_screen.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _index = -1; // -1 = écran d'accueil

  final _titles = const [
    'Gestion des classes',
    'Gestion des étudiants',
    'Gestion des formations',
    'Gestion des absences',
    'Bilan des absences',
    'Graphique des absences',
    'Notes et moyennes',
    'Départements',
    'Matières',
    'Absences par classe, matière et date',
    'Classe avec le plus d’étudiants',
  ];
  final _pages = const [
    GroupsScreen(),
    StudentsScreen(),
    FormationsScreen(),
    AbsencesScreen(),
    AbsenceReportsScreen(graphMode: false),
    AbsenceReportsScreen(graphMode: true),
    NotesScreen(),
    CatalogScreen(subjects: false),
    CatalogScreen(subjects: true),
    ClassAbsenceReportScreen(),
    ClassEnrollmentReportScreen(),
  ];

  void _select(int i) {
    Navigator.pop(context); // ferme le drawer
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == -1 ? 'Scolarité Dashboard' : _titles[_index]),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            const SizedBox(
              width: double.infinity,
              child: DrawerHeader(
                margin: EdgeInsets.zero,
                decoration: BoxDecoration(color: Colors.purple),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.school, size: 36, color: Colors.purple),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Exercise for groups :',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    Text(
                      'DSI33 and DSI31',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.groups, color: Colors.deepOrange),
              title: const Text('Manage groups'),
              onTap: () => _select(0),
            ),
            ListTile(
              leading: const Icon(Icons.summarize, color: Colors.deepOrange),
              title: const Text('Bilan des absences'),
              onTap: () => _select(4),
            ),
            ListTile(
              leading: const Icon(Icons.show_chart, color: Colors.deepOrange),
              title: const Text('Graphique des absences'),
              onTap: () => _select(5),
            ),
            ListTile(
              leading: const Icon(Icons.fact_check, color: Colors.deepOrange),
              title: const Text('Absences classe '),
              onTap: () => _select(9),
            ),
            ListTile(
              leading: const Icon(Icons.groups_2, color: Colors.deepOrange),
              title: const Text('Classe avec le plus d’étudiants'),
              onTap: () => _select(10),
            ),
            ListTile(
              leading: const Icon(Icons.grade, color: Colors.deepOrange),
              title: const Text('Notes et moyennes'),
              onTap: () => _select(6),
            ),
            ListTile(
              leading: const Icon(Icons.apartment, color: Colors.deepOrange),
              title: const Text('Départements'),
              onTap: () => _select(7),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book, color: Colors.deepOrange),
              title: const Text('Matières'),
              onTap: () => _select(8),
            ),
            ListTile(
              leading: const Icon(Icons.school, color: Colors.deepOrange),
              title: const Text('Manage students'),
              onTap: () => _select(1),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book, color: Colors.deepOrange),
              title: const Text('Manage training'),
              onTap: () => _select(2),
            ),
            ListTile(
              leading: const Icon(Icons.event_busy, color: Colors.deepOrange),
              title: const Text('Gestion des absences'),
              onTap: () => _select(3),
            ),
            /*const Divider(),
            ListTile(
              leading: const Icon(Icons.cancel, color: Colors.deepOrange),
              title: const Text('Close'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.deepOrange),
              title: const Text('Logout'),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const Login()),
              ),
            ),*/
          ],
        ),
      ),
      body: _index == -1
          ? const Center(
              child: Text(
                'Welcome to Scolarité!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            )
          : _pages[_index],
    );
  }
}
