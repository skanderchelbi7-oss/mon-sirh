import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_backend.dart';

class AuthProvider extends ChangeNotifier {
  final AuthBackend _backend;

  AuthProvider({AuthBackend? backend})
      : _backend = backend ?? SimulatedAuthBackend();

  User? user;
  bool chargement = false;
  String? erreur;
  String? info;

  bool get connecte => user != null;
  bool get supporteInitialisation => _backend.supporteInitialisation;

  /// Au démarrage : retrouve la session existante
  Future<void> restaurer() async {
    try {
      final u = await _backend.restaurer();
      if (u != null) {
        user = u;
        notifyListeners();
      }
    } catch (_) {}
  }

  String _texte(Object e) => e.toString().replaceFirst('Exception: ', '');

  Future<bool> login(String email, String mdp) async {
    chargement = true;
    erreur = null;
    info = null;
    notifyListeners();
    try {
      user = await _backend.login(email, mdp);
      chargement = false;
      notifyListeners();
      return true;
    } catch (e) {
      erreur = _texte(e);
      chargement = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> initialiserDemo() async {
    chargement = true;
    erreur = null;
    info = null;
    notifyListeners();
    try {
      await _backend.initialiserDemo();
      info = 'Données de démonstration créées. Vous pouvez vous connecter.';
    } catch (e) {
      erreur = _texte(e);
    }
    chargement = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _backend.logout();
    user = null;
    erreur = null;
    info = null;
    notifyListeners();
  }
}
