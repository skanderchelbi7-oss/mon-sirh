import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import 'calendrier_screen.dart';
import 'conges_screen.dart';
import 'dashboard_screen.dart';
import 'fiche_employe_screen.dart';
import 'mon_espace_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _aller(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final pages = <Widget>[
      u.role == Role.employe
          ? MonEspaceScreen(onVoirConges: () => _aller(1))
          : DashboardScreen(onVoirConges: () => _aller(1)),
      const CongesScreen(),
      const CalendrierScreen(),
      const FicheEmployeScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _aller,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Accueil'),
          NavigationDestination(
              icon: Icon(Icons.beach_access_outlined),
              selectedIcon: Icon(Icons.beach_access),
              label: 'Congés'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Calendrier'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}
