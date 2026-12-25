import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employe.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/employe_provider.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';
import 'documents_screen.dart';

class FicheEmployeScreen extends StatelessWidget {
  const FicheEmployeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.user!;
    final ep = context.watch<EmployeProvider>();
    final e = ep.ficheDe(u.email);

    return Centre(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Mon profil',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          _entete(e, u.roleLabel),
          ..._details(e),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Modifier mes infos'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48)),
            onPressed: () => _modifier(context, e),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Mes documents PDF'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DocumentsScreen(employe: e)),
            ),
          ),
          if (u.role == Role.rhAdmin) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.groups_outlined),
              label: const Text('Liste de tous les employés'),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const _ListeEmployes()),
              ),
            ),
          ],
          const SizedBox(height: 10),
          TextButton.icon(
            icon: const Icon(Icons.logout, color: Color(0xFFD93A3A)),
            label: const Text('Se déconnecter',
                style: TextStyle(color: Color(0xFFD93A3A))),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
    );
  }

  void _modifier(BuildContext context, Employe e) {
    final tel = TextEditingController(text: e.telephone);
    final adr = TextEditingController(text: e.adresse);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 4, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Modifier mes informations',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text(
                  'Seuls le téléphone et l\'adresse peuvent être modifiés.',
                  style: TextStyle(color: kMuted, fontSize: 13)),
              const SizedBox(height: 16),
              TextField(
                controller: tel,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Téléphone'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: adr,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Adresse'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (tel.text.trim().isEmpty || adr.text.trim().isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                        content: Text('Téléphone et adresse sont obligatoires.')));
                    return;
                  }
                  context.read<EmployeProvider>().modifierContact(e.email,
                      telephone: tel.text.trim(), adresse: adr.text.trim());
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Informations mises à jour')));
                },
                child: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _entete(Employe e, String role) => carte(
      Row(
        children: [
          AvatarInitiales(e.nom, radius: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.nom,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                Text(e.poste, style: const TextStyle(color: kMuted)),
                const SizedBox(height: 4),
                Text(role,
                    style: const TextStyle(
                        color: kPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );

Widget _ligne(String a, String b) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 4,
              child: Text(a,
                  style: const TextStyle(color: kMuted, fontSize: 13))),
          Expanded(
              flex: 6,
              child: Text(b,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13))),
        ],
      ),
    );

Widget _section(String titre, List<Widget> lignes) => carte(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: kPrimary)),
          const SizedBox(height: 6),
          ...lignes,
        ],
      ),
    );

List<Widget> _details(Employe e) => [
      _section('Informations personnelles', [
        _ligne('Date de naissance', e.dateNaissance),
        _ligne('Nationalité', e.nationalite),
        _ligne('Matricule', e.matricule),
      ]),
      _section('Contrat', [
        _ligne('Type', e.typeContrat),
        _ligne("Date d'embauche", e.dateEmbauche),
        _ligne('Salaire', e.salaire),
      ]),
      _section('Contact', [
        _ligne('Email', e.email),
        _ligne('Téléphone', e.telephone),
        _ligne('Adresse', e.adresse),
      ]),
      _section('Documents', [
        for (final d in e.documents) _ligne('•', d),
      ]),
    ];

class _ListeEmployes extends StatelessWidget {
  const _ListeEmployes();

  @override
  Widget build(BuildContext context) {
    final liste = context.watch<EmployeProvider>().tous;
    return Scaffold(
      appBar: AppBar(title: const Text('Employés')),
      body: Centre(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final e in liste)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => _FicheLecture(e.email)),
                ),
                child: carte(
                  Row(
                    children: [
                      AvatarInitiales(e.nom),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.nom,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text('${e.poste} · ${e.matricule}',
                                style: const TextStyle(
                                    fontSize: 12, color: kMuted)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: kMuted),
                    ],
                  ),
                  padding: const EdgeInsets.all(12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fiche d'un employé en lecture seule (vue RH)
class _FicheLecture extends StatelessWidget {
  final String email;
  const _FicheLecture(this.email);

  @override
  Widget build(BuildContext context) {
    final e = context.watch<EmployeProvider>().ficheDe(email);
    return Scaffold(
      appBar: AppBar(title: Text(e.nom)),
      body: Centre(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _entete(e, e.typeContrat),
            ..._details(e),
            ElevatedButton.icon(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Documents PDF'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DocumentsScreen(employe: e)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
