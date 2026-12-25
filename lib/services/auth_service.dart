import 'dart:convert';
import 'package:jwt_decode/jwt_decode.dart';
import '../models/user.dart';

/// Compte de démonstration affiché sur l'écran de connexion
class CompteDemo {
  final String libelle;
  final String email;
  final String mdp;
  const CompteDemo(this.libelle, this.email, this.mdp);
}

class AuthService {
  static const comptesDemo = [
    CompteDemo('RH Admin', 'rh@carthagetech.tn', 'rh1234'),
    CompteDemo('Manager', 'manager@carthagetech.tn', 'manager1234'),
    CompteDemo('Employé', 'employe@carthagetech.tn', 'employe1234'),
  ];

  // Utilisateurs simulés (mot de passe en clair : simulation uniquement)
  static const comptes = [
    {
      'id': '1',
      'nom': 'Ines Jebali',
      'email': 'rh@carthagetech.tn',
      'mdp': 'rh1234',
      'role': 'rhAdmin'
    },
    {
      'id': '2',
      'nom': 'Mohamed Karray',
      'email': 'manager@carthagetech.tn',
      'mdp': 'manager1234',
      'role': 'manager'
    },
    {
      'id': '3',
      'nom': 'Sami Ben Ali',
      'email': 'employe@carthagetech.tn',
      'mdp': 'employe1234',
      'role': 'employe'
    },
    {
      'id': '4',
      'nom': 'Yassine Trabelsi',
      'email': 'yassine@carthagetech.tn',
      'mdp': 'yassine1234',
      'role': 'employe'
    },
    {
      'id': '5',
      'nom': 'Amel Gharbi',
      'email': 'amel@carthagetech.tn',
      'mdp': 'amel1234',
      'role': 'employe'
    },
    {
      'id': '6',
      'nom': 'Nour Mejri',
      'email': 'nour@carthagetech.tn',
      'mdp': 'nour1234',
      'role': 'employe'
    },
  ];

  String _b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');

  /// Retourne un faux token JWT, ou lance une exception si identifiants faux.
  Future<String> login(String email, String mdp) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final c = comptes.where(
      (c) => c['email'] == email.trim().toLowerCase() && c['mdp'] == mdp,
    );
    if (c.isEmpty) throw Exception('Email ou mot de passe incorrect');
    final u = c.first;
    final exp =
        DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/
            1000;
    final header = _b64({'alg': 'HS256', 'typ': 'JWT'});
    final payload = _b64({
      'sub': u['id'],
      'nom': u['nom'],
      'email': u['email'],
      'role': u['role'],
      'exp': exp,
    });
    return '$header.$payload.signature_simulee';
  }

  User userFromToken(String token) {
    final p = Jwt.parseJwt(token);
    return User(
      id: p['sub'],
      nom: p['nom'],
      email: p['email'],
      role: Role.values.firstWhere((r) => r.name == p['role']),
    );
  }

  bool estValide(String token) => !Jwt.isExpired(token);
}
