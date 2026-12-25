import '../utils/format.dart';

enum StatutConge { enAttente, approuvee, refusee }

class Conge {
  final String id;
  final String employeEmail;
  final String employeNom;
  final String type;
  final DateTime debut;
  final DateTime fin;
  final String commentaire;
  final StatutConge statut;

  const Conge({
    required this.id,
    required this.employeEmail,
    required this.employeNom,
    required this.type,
    required this.debut,
    required this.fin,
    this.commentaire = '',
    this.statut = StatutConge.enAttente,
  });

  /// Nombre de jours (début et fin inclus)
  int get duree => nbJours(debut, fin);

  String get statutLabel {
    switch (statut) {
      case StatutConge.enAttente:
        return 'En attente';
      case StatutConge.approuvee:
        return 'Approuvée';
      case StatutConge.refusee:
        return 'Refusée';
    }
  }

  /// Le congé couvre-t-il ce jour ?
  bool couvre(DateTime d) {
    final j = sansHeure(d);
    return !j.isBefore(sansHeure(debut)) && !j.isAfter(sansHeure(fin));
  }

  /// Le congé chevauche-t-il la période [a, b] ?
  bool chevauche(DateTime a, DateTime b) =>
      !sansHeure(debut).isAfter(sansHeure(b)) &&
      !sansHeure(fin).isBefore(sansHeure(a));

  static String _deux(int n) => n.toString().padLeft(2, '0');
  static String _iso(DateTime d) => '${d.year}-${_deux(d.month)}-${_deux(d.day)}';

  /// Format stocké dans Firestore
  Map<String, dynamic> toMap() => {
        'employeEmail': employeEmail,
        'employeNom': employeNom,
        'type': type,
        'debut': _iso(debut),
        'fin': _iso(fin),
        'commentaire': commentaire,
        'statut': statut.name,
      };

  factory Conge.fromMap(String id, Map<String, dynamic> m) => Conge(
        id: id,
        employeEmail: (m['employeEmail'] ?? '') as String,
        employeNom: (m['employeNom'] ?? '') as String,
        type: (m['type'] ?? '') as String,
        debut: DateTime.parse(m['debut'] as String),
        fin: DateTime.parse(m['fin'] as String),
        commentaire: (m['commentaire'] ?? '') as String,
        statut: StatutConge.values.firstWhere(
          (s) => s.name == m['statut'],
          orElse: () => StatutConge.enAttente,
        ),
      );

  Conge avecStatut(StatutConge s) => Conge(
        id: id,
        employeEmail: employeEmail,
        employeNom: employeNom,
        type: type,
        debut: debut,
        fin: fin,
        commentaire: commentaire,
        statut: s,
      );
}

const typesConge = [
  'Congé annuel payé',
  'Congé maladie',
  'Congé exceptionnel',
  'Congé sans solde',
];
