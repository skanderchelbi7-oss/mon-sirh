import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/conge.dart';
import '../models/employe.dart';
import '../models/user.dart';
import '../utils/format.dart';

class CongeProvider extends ChangeNotifier {
  static const soldeInitial = 18;
  static const typeAnnuel = 'Congé annuel payé';

  final FirebaseFirestore? _db;
  final List<Conge> _conges = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _abo;

  /// Sans [firestore] : données locales de démonstration (tests).
  /// Avec [firestore] : les congés viennent de la collection `conges`.
  CongeProvider({FirebaseFirestore? firestore}) : _db = firestore {
    if (firestore == null) _conges.addAll(donneesDemo());
  }

  /// Démarre / arrête l'écoute de Firestore selon l'état de connexion.
  void suivre(bool connecte) {
    final db = _db;
    if (db == null) return;
    if (connecte && _abo == null) {
      _abo = db.collection('conges').snapshots().listen((snap) {
        _conges
          ..clear()
          ..addAll(snap.docs.map((d) => Conge.fromMap(d.id, d.data())));
        notifyListeners();
      }, onError: (_) {});
    } else if (!connecte && _abo != null) {
      _abo!.cancel();
      _abo = null;
      _conges.clear();
    }
  }

  @override
  void dispose() {
    _abo?.cancel();
    super.dispose();
  }

  /// Données de démonstration, calculées par rapport à la date du jour
  /// pour que le tableau de bord ait toujours du contenu.
  static List<Conge> donneesDemo() {
    final t = sansHeure(DateTime.now());
    DateTime d(int n) => DateTime(t.year, t.month, t.day + n);
    return [
      Conge(
        id: '1',
        employeEmail: 'employe@carthagetech.tn',
        employeNom: 'Sami Ben Ali',
        type: typeAnnuel,
        debut: d(10),
        fin: d(13),
      ),
      Conge(
        id: '2',
        employeEmail: 'employe@carthagetech.tn',
        employeNom: 'Sami Ben Ali',
        type: 'Congé exceptionnel',
        debut: d(-14),
        fin: d(-14),
        statut: StatutConge.approuvee,
      ),
      Conge(
        id: '3',
        employeEmail: 'employe@carthagetech.tn',
        employeNom: 'Sami Ben Ali',
        type: 'Congé sans solde',
        debut: d(-35),
        fin: d(-34),
        statut: StatutConge.refusee,
      ),
      Conge(
        id: '4',
        employeEmail: 'yassine@carthagetech.tn',
        employeNom: 'Yassine Trabelsi',
        type: 'Congé exceptionnel',
        debut: d(17),
        fin: d(17),
      ),
      Conge(
        id: '5',
        employeEmail: 'yassine@carthagetech.tn',
        employeNom: 'Yassine Trabelsi',
        type: typeAnnuel,
        debut: d(0),
        fin: d(2),
        statut: StatutConge.approuvee,
      ),
      Conge(
        id: '6',
        employeEmail: 'yassine@carthagetech.tn',
        employeNom: 'Yassine Trabelsi',
        type: typeAnnuel,
        debut: d(-45),
        fin: d(-41),
        statut: StatutConge.approuvee,
      ),
      Conge(
        id: '7',
        employeEmail: 'amel@carthagetech.tn',
        employeNom: 'Amel Gharbi',
        type: 'Congé sans solde',
        debut: d(20),
        fin: d(21),
      ),
      Conge(
        id: '8',
        employeEmail: 'amel@carthagetech.tn',
        employeNom: 'Amel Gharbi',
        type: typeAnnuel,
        debut: d(-75),
        fin: d(-71),
        statut: StatutConge.approuvee,
      ),
      Conge(
        id: '9',
        employeEmail: 'nour@carthagetech.tn',
        employeNom: 'Nour Mejri',
        type: 'Congé maladie',
        debut: d(-3),
        fin: d(-2),
        statut: StatutConge.approuvee,
      ),
      Conge(
        id: '10',
        employeEmail: 'nour@carthagetech.tn',
        employeNom: 'Nour Mejri',
        type: typeAnnuel,
        debut: d(-100),
        fin: d(-96),
        statut: StatutConge.approuvee,
      ),
    ];
  }

  bool _dansEquipe(Conge c) => equipeManager.contains(c.employeEmail);

  /// Demandes visibles selon le rôle :
  /// RH = toutes, Manager = son équipe + les siennes, Employé = les siennes.
  List<Conge> pourUtilisateur(User u) {
    Iterable<Conge> l;
    switch (u.role) {
      case Role.rhAdmin:
        l = _conges;
        break;
      case Role.manager:
        l = _conges.where((c) => _dansEquipe(c) || c.employeEmail == u.email);
        break;
      case Role.employe:
        l = _conges.where((c) => c.employeEmail == u.email);
        break;
    }
    final r = l.toList();
    r.sort((a, b) => b.debut.compareTo(a.debut));
    return r;
  }

  /// Qui peut approuver ou refuser ? Jamais sa propre demande.
  /// RH : toutes les autres. Manager : celles de son équipe.
  bool peutValider(User u, Conge c) {
    if (c.statut != StatutConge.enAttente || c.employeEmail == u.email) {
      return false;
    }
    if (u.role == Role.rhAdmin) return true;
    if (u.role == Role.manager) return _dansEquipe(c);
    return false;
  }

  /// Demandes en attente que cet utilisateur peut traiter
  List<Conge> aValider(User u) =>
      pourUtilisateur(u).where((c) => peutValider(u, c)).toList();

  /// Ses propres demandes en attente
  int enAttentePerso(User u) => _conges
      .where((c) =>
          c.employeEmail == u.email && c.statut == StatutConge.enAttente)
      .length;

  /// Nombre de personnes concernées par le tableau de bord
  int effectif(User u) {
    if (u.role == Role.rhAdmin) return employesDemo.length;
    if (u.role == Role.manager) return equipeManager.length + 1;
    return 1;
  }

  /// Nombre de personnes en congé approuvé à cette date (dans la portée du rôle)
  int absentsLe(User u, DateTime date) {
    final emails = pourUtilisateur(u)
        .where((c) => c.statut == StatutConge.approuvee && c.couvre(date))
        .map((c) => c.employeEmail)
        .toSet();
    return emails.length;
  }

  /// Jours d'absence approuvés par mois sur les [nb] derniers mois
  /// (mois de [ref] inclus), du plus ancien au plus récent.
  List<int> absencesParMois(User u, DateTime ref, {int nb = 6}) {
    final approuvees = pourUtilisateur(u)
        .where((c) => c.statut == StatutConge.approuvee)
        .toList();
    final res = <int>[];
    for (var i = nb - 1; i >= 0; i--) {
      final debutMois = DateTime(ref.year, ref.month - i, 1);
      final finMois = DateTime(ref.year, ref.month - i + 1, 0);
      var total = 0;
      for (final c in approuvees) {
        final a = sansHeure(c.debut).isAfter(debutMois)
            ? sansHeure(c.debut)
            : debutMois;
        final b =
            sansHeure(c.fin).isBefore(finMois) ? sansHeure(c.fin) : finMois;
        if (!b.isBefore(a)) total += nbJours(a, b);
      }
      res.add(total);
    }
    return res;
  }

  /// Solde = 18 jours - jours de congé annuel (approuvés ou en attente)
  int solde(String email) {
    final pris = _conges
        .where((c) =>
            c.employeEmail == email &&
            c.type == typeAnnuel &&
            c.statut != StatutConge.refusee)
        .fold<int>(0, (s, c) => s + c.duree);
    return soldeInitial - pris;
  }

  /// Vérifie une nouvelle demande. Retourne un message d'erreur, ou null si OK.
  String? valider({
    required String email,
    required String type,
    required DateTime debut,
    required DateTime fin,
  }) {
    final d = sansHeure(debut), f = sansHeure(fin);
    if (f.isBefore(d)) {
      return 'La date de fin doit être après la date de début.';
    }
    if (d.isBefore(sansHeure(DateTime.now()))) {
      return 'La date de début ne peut pas être dans le passé.';
    }
    final chevauche = _conges.any((c) =>
        c.employeEmail == email &&
        c.statut != StatutConge.refusee &&
        c.chevauche(d, f));
    if (chevauche) return 'Une demande existe déjà sur cette période.';
    if (type == typeAnnuel) {
      final jours = nbJours(d, f);
      final restant = solde(email);
      if (jours > restant) {
        return 'Solde insuffisant : $jours jours demandés, $restant restants.';
      }
    }
    return null;
  }

  String nouvelId() =>
      _db?.collection('conges').doc().id ??
      DateTime.now().microsecondsSinceEpoch.toString();

  void ajouter(Conge c) {
    final db = _db;
    if (db == null) {
      _conges.add(c);
      notifyListeners();
      return;
    }
    db.collection('conges').doc(c.id).set(c.toMap());
  }

  void changerStatut(String id, StatutConge s) {
    final db = _db;
    if (db != null) {
      db.collection('conges').doc(id).update({'statut': s.name});
      return;
    }
    final i = _conges.indexWhere((c) => c.id == id);
    if (i >= 0) {
      _conges[i] = _conges[i].avecStatut(s);
      notifyListeners();
    }
  }
}
