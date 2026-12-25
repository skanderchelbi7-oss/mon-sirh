import 'package:flutter_test/flutter_test.dart';
import 'package:mon_sirh/models/conge.dart';
import 'package:mon_sirh/models/user.dart';
import 'package:mon_sirh/providers/conge_provider.dart';
import 'package:mon_sirh/utils/format.dart';

const rh = User(
    id: '1', nom: 'Ines Jebali', email: 'rh@carthagetech.tn', role: Role.rhAdmin);
const manager = User(
    id: '2',
    nom: 'Mohamed Karray',
    email: 'manager@carthagetech.tn',
    role: Role.manager);
const sami = User(
    id: '3',
    nom: 'Sami Ben Ali',
    email: 'employe@carthagetech.tn',
    role: Role.employe);

void main() {
  test('durée inclusive', () {
    expect(nbJours(DateTime(2027, 1, 5), DateTime(2027, 1, 8)), 4);
    expect(nbJours(DateTime(2027, 1, 5), DateTime(2027, 1, 5)), 1);
  });

  test('formats', () {
    expect(fmtMontant(1200), '1 200');
    expect(fmtMontant(1035.348, decimales: 3), '1 035,348');
    expect(initialesDe('Sami Ben Ali'), 'SB');
  });

  test("l'employé ne voit que ses demandes", () {
    final cp = CongeProvider();
    final l = cp.pourUtilisateur(sami);
    expect(l, isNotEmpty);
    expect(l.every((c) => c.employeEmail == sami.email), true);
  });

  test('le RH voit toutes les demandes, le manager celles de son équipe', () {
    final cp = CongeProvider();
    expect(cp.pourUtilisateur(rh).length,
        greaterThanOrEqualTo(cp.pourUtilisateur(manager).length));
  });

  test('solde = 18 - congés annuels non refusés', () {
    final cp = CongeProvider();
    // Sami : 4 jours de congé annuel en attente
    expect(cp.solde(sami.email), 14);
  });

  test("approbation par le manager, jamais sur sa propre demande", () {
    final cp = CongeProvider();
    final attente = cp
        .pourUtilisateur(manager)
        .firstWhere((c) => c.statut == StatutConge.enAttente);
    expect(cp.peutValider(manager, attente), true);
    expect(cp.peutValider(sami, attente), false);
    cp.changerStatut(attente.id, StatutConge.approuvee);
    expect(cp.pourUtilisateur(manager).firstWhere((c) => c.id == attente.id).statut,
        StatutConge.approuvee);
  });

  test('validation : solde insuffisant, chevauchement, dates', () {
    final cp = CongeProvider();
    final auj = sansHeure(DateTime.now());
    // 30 jours > solde
    expect(
        cp.valider(
            email: sami.email,
            type: CongeProvider.typeAnnuel,
            debut: auj.add(const Duration(days: 100)),
            fin: auj.add(const Duration(days: 130))),
        contains('Solde insuffisant'));
    // chevauche la demande en attente (aujourd'hui + 10 à + 13)
    expect(
        cp.valider(
            email: sami.email,
            type: 'Congé maladie',
            debut: auj.add(const Duration(days: 11)),
            fin: auj.add(const Duration(days: 12))),
        contains('existe déjà'));
    // fin avant début
    expect(
        cp.valider(
            email: sami.email,
            type: 'Congé maladie',
            debut: auj.add(const Duration(days: 50)),
            fin: auj.add(const Duration(days: 49))),
        contains('après'));
    // demande valide
    expect(
        cp.valider(
            email: sami.email,
            type: 'Congé maladie',
            debut: auj.add(const Duration(days: 50)),
            fin: auj.add(const Duration(days: 51))),
        isNull);
  });

  test('absences par mois : 6 valeurs, jamais négatives', () {
    final cp = CongeProvider();
    final v = cp.absencesParMois(rh, DateTime.now());
    expect(v.length, 6);
    expect(v.every((x) => x >= 0), true);
  });
}
