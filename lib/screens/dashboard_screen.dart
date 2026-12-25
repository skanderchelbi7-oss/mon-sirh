import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/conge.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/conge_provider.dart';
import '../utils/format.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';

/// Dashboard RH (rôle RH Admin) et Dashboard équipe (rôle Manager).
/// Tous les chiffres sont calculés à partir des demandes de congé.
class DashboardScreen extends StatelessWidget {
  final VoidCallback? onVoirConges;
  const DashboardScreen({super.key, this.onVoirConges});

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final cp = context.watch<CongeProvider>();
    final maintenant = DateTime.now();
    final estRh = u.role == Role.rhAdmin;

    final effectif = cp.effectif(u);
    final absents = cp.absentsLe(u, maintenant);
    final taux = effectif == 0 ? 0.0 : absents * 100 / effectif;
    final enCours = cp
        .pourUtilisateur(u)
        .where((c) => c.statut == StatutConge.approuvee && c.couvre(maintenant))
        .length;
    final aValider = cp.aValider(u);
    final parMois = cp.absencesParMois(u, maintenant);
    final maxY = parMois.fold<int>(0, (m, v) => v > m ? v : m);
    final prochainFerie = _prochainFerie(maintenant);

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
                    Text(
                        estRh
                            ? 'Dashboard RH · ${u.roleLabel}'
                            : 'Tableau de bord de mon équipe · ${u.roleLabel}',
                        style: const TextStyle(color: kMuted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: StatCard(
                    icon: Icons.trending_up,
                    label: "Taux d'absentéisme",
                    valeur: '${taux.toStringAsFixed(1).replaceAll('.', ',')} %'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                    icon: Icons.beach_access,
                    label: 'Congés en cours',
                    valeur: '$enCours',
                    onTap: onVoirConges),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                    icon: Icons.pending_actions,
                    label: 'À valider',
                    valeur: '${aValider.length}',
                    onTap: onVoirConges),
              ),
            ],
          ),
          const SizedBox(height: 20),
          carte(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Jours d\'absence par mois',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Congés approuvés, 6 derniers mois',
                    style: TextStyle(fontSize: 12, color: kMuted)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 170,
                  child: BarChart(
                    BarChartData(
                      maxY: (maxY < 4 ? 4 : maxY + 2).toDouble(),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(),
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 26,
                            getTitlesWidget: (v, meta) {
                              final i = v.toInt();
                              final m = DateTime(
                                  maintenant.year,
                                  maintenant.month - (parMois.length - 1 - i),
                                  1);
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(moisCourts[m.month - 1],
                                    style: const TextStyle(
                                        fontSize: 11, color: kMuted)),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < parMois.length; i++)
                          BarChartGroupData(x: i, barRods: [
                            BarChartRodData(
                              toY: parMois[i].toDouble(),
                              color: i == parMois.length - 1
                                  ? kPrimary
                                  : const Color(0xFF9CC3F2),
                              width: 22,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          titreSection('Alertes'),
          if (aValider.isEmpty)
            carte(const Row(children: [
              Icon(Icons.check_circle, color: Color(0xFF1E9E5A)),
              SizedBox(width: 10),
              Expanded(child: Text('Aucune demande en attente.')),
            ])),
          for (final c in aValider.take(4))
            carte(
              Row(
                children: [
                  AvatarInitiales(c.employeNom, radius: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.employeNom,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                            '${c.type} · ${fmtPeriodeCourte(c.debut, c.fin)} (${c.duree} j)',
                            style: const TextStyle(
                                fontSize: 12, color: kMuted)),
                      ],
                    ),
                  ),
                  const StatutBadge(StatutConge.enAttente),
                ],
              ),
              padding: const EdgeInsets.all(12),
            ),
          if (aValider.length > 4)
            TextButton(
                onPressed: onVoirConges,
                child: Text('Voir les ${aValider.length} demandes')),
          if (prochainFerie != null)
            carte(
              Row(
                children: [
                  const Icon(Icons.flag, color: Color(0xFFD93A3A)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        'Prochain jour férié : ${prochainFerie.value} '
                        '(${fmtDate(prochainFerie.key)})',
                        style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
            ),
        ],
      ),
    );
  }

  /// Prochain jour férié tunisien à date fixe (dans l'année en cours ou suivante)
  MapEntry<DateTime, String>? _prochainFerie(DateTime ref) {
    final auj = sansHeure(ref);
    for (var j = 0; j <= 366; j++) {
      final d = auj.add(Duration(days: j));
      final n = nomFerie(d);
      if (n != null) return MapEntry(d, n);
    }
    return null;
  }
}
