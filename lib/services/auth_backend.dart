import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:jwt_decode/jwt_decode.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/employe.dart';
import '../models/user.dart';
import '../providers/conge_provider.dart';
import 'auth_service.dart';

/// Source d'authentification : simulée (tests) ou Firebase (application).
abstract class AuthBackend {
  bool get supporteInitialisation => false;
  Future<User?> restaurer();
  Future<User> login(String email, String mdp);
  Future<void> logout();
  Future<void> initialiserDemo() async {}
}

/// Version locale : faux JWT, aucune connexion réseau.
class SimulatedAuthBackend extends AuthBackend {
  final _service = AuthService();

  @override
  Future<User?> restaurer() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null && _service.estValide(token)) {
      return _service.userFromToken(token);
    }
    return null;
  }

  @override
  Future<User> login(String email, String mdp) async {
    final token = await _service.login(email, mdp);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    return _service.userFromToken(token);
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}

/// Firebase Authentication (email + mot de passe) ; le rôle est lu dans
/// Firestore : collection `users`, document = uid.
class FirebaseAuthBackend extends AuthBackend {
  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _db;

  FirebaseAuthBackend({fb.FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? fb.FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  @override
  bool get supporteInitialisation => true;

  String _message(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'Email ou mot de passe incorrect';
      case 'too-many-requests':
        return 'Trop de tentatives, réessayez plus tard';
      case 'network-request-failed':
        return 'Pas de connexion internet';
      case 'operation-not-allowed':
        return "Activez Email/Mot de passe dans Firebase > Authentication";
      default:
        return 'Erreur de connexion ($code)';
    }
  }

  Future<User> _profil(fb.User u) async {
    // L'ID token Firebase est un vrai JWT
    final token = await u.getIdToken();
    if (token == null || Jwt.isExpired(token)) {
      await _auth.signOut();
      throw Exception('Session expirée, reconnectez-vous');
    }
    final doc = await _db.collection('users').doc(u.uid).get();
    final data = doc.data();
    if (data == null) {
      await _auth.signOut();
      throw Exception(
          'Compte non initialisé : touchez « Initialiser les données de démonstration ».');
    }
    return User(
      id: u.uid,
      nom: (data['nom'] ?? u.email ?? '') as String,
      email: (data['email'] ?? u.email ?? '') as String,
      role: Role.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => Role.employe,
      ),
    );
  }

  @override
  Future<User?> restaurer() async {
    final u = await _auth.authStateChanges().first;
    if (u == null) return null;
    try {
      return await _profil(u);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<User> login(String email, String mdp) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: mdp,
      );
      return await _profil(cred.user!);
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_message(e.code));
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  /// Crée les 6 comptes, leurs profils, les employés et les congés de démo.
  /// Peut être relancé sans danger.
  @override
  Future<void> initialiserDemo() async {
    try {
      for (final c in AuthService.comptes) {
        final email = c['email']!;
        final mdp = c['mdp']!;
        fb.UserCredential cred;
        try {
          cred = await _auth.createUserWithEmailAndPassword(
              email: email, password: mdp);
        } on fb.FirebaseAuthException catch (e) {
          if (e.code != 'email-already-in-use') rethrow;
          cred = await _auth.signInWithEmailAndPassword(
              email: email, password: mdp);
        }
        await _db.collection('users').doc(cred.user!.uid).set({
          'nom': c['nom'],
          'email': email,
          'role': c['role'],
        });
      }
      for (final e in employesDemo) {
        await _db.collection('employes').doc(e.email).set(e.toMap());
      }
      final vide =
          (await _db.collection('conges').limit(1).get()).docs.isEmpty;
      if (vide) {
        for (final c in CongeProvider.donneesDemo()) {
          await _db.collection('conges').doc(c.id).set(c.toMap());
        }
      }
    } on fb.FirebaseAuthException catch (e) {
      throw Exception(_message(e.code));
    } finally {
      await _auth.signOut();
    }
  }
}
