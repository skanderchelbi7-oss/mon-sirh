import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/conge.dart';
import '../providers/auth_provider.dart';
import '../providers/conge_provider.dart';
import '../providers/employe_provider.dart';
import '../utils/format.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';
import 'conges_screen.dart';

/// Accueil du rôle Employé : accès limité à ses propres données.
class MonEspaceScreen extends StatelessWidget {
  final VoidCallback? onVoirConges;
  const MonEspaceScreen({super.key, this.onVoirConges});

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final cp = context.watch<CongeProvider>();
    final fiche = context.watch<EmployeProvider>().ficheDe(u.email);
    final mes = cp.pourUtilisateur(u);
    final solde = cp.solde(u.email);
    final auj = sansHeure(DateTime.now());
    final prochains = mes
        .where((c) =>
            c.statut == StatutConge.approuvee && !sansHeure(c.fin).isBefore(auj))
        .toList()
      ..sort((a, b) => a.debut.compareTo(b.debut));
    final prochain = prochains.isEmpty ? null : prochains.first;
    final attente = cp.enAttentePerso(u);

    return Centre(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              AvatarInitiales(u.nom, radius: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bonjour, ${u.nom.split(' ').first}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    Text('Mon espace · ${fiche.poste}',
                        style: const TextStyle(color: kMuted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          carte(
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                      color: kPaleBlue, shape: BoxShape.circle),
                  child: const Icon(Icons.beach_access, color: kPrimary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Solde de congés',
                          style: TextStyle(color: kMuted, fontSize: 13)),
                      Text('$solde jours restants',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: StatCard(
                    icon: Icons.hourglass_empty,
                    label: 'Mes demandes en attente',
                    valeur: '$attente',
                    onTap: onVoirConges),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                    icon: Icons.event_available,
                    label: 'Prochain congé',
                    valeur: prochain == null
                        ? '—'
                        : fmtPeriodeCourte(prochain.debut, prochain.fin)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Nouvelle demande de congé'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NouvelleDemandeScreen()),
            ),
          ),
          titreSection('Mes dernières demandes'),
          if (mes.isEmpty) carte(const Text('Aucune demande pour le moment.')),
          for (final c in mes.take(3))
            carte(
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.type,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${fmtPeriode(c.debut, c.fin)} · ${c.duree} j',
                            style: const TextStyle(
                                fontSize: 12, color: kMuted)),
                      ],
                    ),
                  ),
                  StatutBadge(c.statut),
                ],
              ),
              padding: const EdgeInsets.all(12),
            ),
        ],
      ),
    );
  }
}
