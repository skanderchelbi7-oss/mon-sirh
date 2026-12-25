enum Role { rhAdmin, manager, employe }

class User {
  final String id;
  final String nom;
  final String email;
  final Role role;

  const User({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
  });

  String get roleLabel {
    switch (role) {
      case Role.rhAdmin:
        return 'RH Admin';
      case Role.manager:
        return 'Manager';
      case Role.employe:
        return 'Employé';
    }
  }

  String get initiales {
    final p = nom.split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : nom[0];
  }
}
