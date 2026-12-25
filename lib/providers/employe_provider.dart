import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/employe.dart';

class EmployeProvider extends ChangeNotifier {
  final FirebaseFirestore? _db;
  final List<Employe> _liste = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _abo;

  /// Sans [firestore] : données locales de démonstration (tests).
  EmployeProvider({FirebaseFirestore? firestore}) : _db = firestore {
    if (firestore == null) _liste.addAll(employesDemo);
  }

  /// Démarre / arrête l'écoute de la collection `employes`.
  void suivre(bool connecte) {
    final db = _db;
    if (db == null) return;
    if (connecte && _abo == null) {
      _abo = db.collection('employes').snapshots().listen((snap) {
        _liste
          ..clear()
          ..addAll(snap.docs.map((d) => Employe.fromMap(d.data())))
          ..sort((a, b) => a.matricule.compareTo(b.matricule));
        notifyListeners();
      }, onError: (_) {});
    } else if (!connecte && _abo != null) {
      _abo!.cancel();
      _abo = null;
      _liste.clear();
    }
  }

  @override
  void dispose() {
    _abo?.cancel();
    super.dispose();
  }

  List<Employe> get tous => List.unmodifiable(_liste);

  /// Les membres de l'équipe du manager
  List<Employe> get equipe =>
      _liste.where((e) => equipeManager.contains(e.email)).toList();

  Employe ficheDe(String email) => _liste.firstWhere(
        (e) => e.email == email,
        orElse: () => _liste.isNotEmpty ? _liste.first : employesDemo.first,
      );

  void modifierContact(
    String email, {
    required String telephone,
    required String adresse,
  }) {
    final db = _db;
    if (db != null) {
      db
          .collection('employes')
          .doc(email)
          .update({'telephone': telephone, 'adresse': adresse});
      return;
    }
    final i = _liste.indexWhere((e) => e.email == email);
    if (i < 0) return;
    _liste[i] = _liste[i].copieAvec(telephone: telephone, adresse: adresse);
    notifyListeners();
  }
}
