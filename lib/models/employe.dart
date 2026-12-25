import '../utils/format.dart';

class Employe {
  final String nom;
  final String poste;
  final String dateNaissance;
  final String nationalite;
  final String matricule;
  final String typeContrat;
  final String dateEmbauche;
  final double salaireBrut;
  final String email;
  final String telephone;
  final String adresse;
  final List<String> documents;

  const Employe({
    required this.nom,
    required this.poste,
    required this.dateNaissance,
    required this.nationalite,
    required this.matricule,
    required this.typeContrat,
    required this.dateEmbauche,
    required this.salaireBrut,
    required this.email,
    required this.telephone,
    required this.adresse,
    required this.documents,
  });

  String get initiales {
    final p = nom.split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : nom[0];
  }

  String get salaire => '${fmtMontant(salaireBrut)} TND brut / mois';

  Map<String, dynamic> toMap() => {
        'nom': nom,
        'poste': poste,
        'dateNaissance': dateNaissance,
        'nationalite': nationalite,
        'matricule': matricule,
        'typeContrat': typeContrat,
        'dateEmbauche': dateEmbauche,
        'salaireBrut': salaireBrut,
        'email': email,
        'telephone': telephone,
        'adresse': adresse,
        'documents': documents,
      };

  factory Employe.fromMap(Map<String, dynamic> m) => Employe(
        nom: (m['nom'] ?? '') as String,
        poste: (m['poste'] ?? '') as String,
        dateNaissance: (m['dateNaissance'] ?? '') as String,
        nationalite: (m['nationalite'] ?? '') as String,
        matricule: (m['matricule'] ?? '') as String,
        typeContrat: (m['typeContrat'] ?? '') as String,
        dateEmbauche: (m['dateEmbauche'] ?? '') as String,
        salaireBrut: ((m['salaireBrut'] ?? 0) as num).toDouble(),
        email: (m['email'] ?? '') as String,
        telephone: (m['telephone'] ?? '') as String,
        adresse: (m['adresse'] ?? '') as String,
        documents: List<String>.from((m['documents'] ?? const []) as List),
      );

  Employe copieAvec({String? telephone, String? adresse}) {
    return Employe(
      nom: nom,
      poste: poste,
      dateNaissance: dateNaissance,
      nationalite: nationalite,
      matricule: matricule,
      typeContrat: typeContrat,
      dateEmbauche: dateEmbauche,
      salaireBrut: salaireBrut,
      email: email,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      documents: documents,
    );
  }
}

/// Équipe du manager Mohamed Karray (simulation)
const equipeManager = [
  'employe@carthagetech.tn',
  'yassine@carthagetech.tn',
  'amel@carthagetech.tn',
  'nour@carthagetech.tn',
];

/// Employés simulés. La clé de liaison avec le compte est l'email.
const employesDemo = <Employe>[
  Employe(
    nom: 'Ines Jebali',
    poste: 'Responsable RH',
    dateNaissance: '2 mai 1989',
    nationalite: 'Tunisienne',
    matricule: 'CT-0001',
    typeContrat: 'CDI',
    dateEmbauche: '1 févr. 2018',
    salaireBrut: 3200.0,
    email: 'rh@carthagetech.tn',
    telephone: '+216 22 111 222',
    adresse: 'Avenue Habib Bourguiba, 1001 Tunis, Tunisie',
    documents: ['CV', 'CIN', 'Contrat de travail'],
  ),
  Employe(
    nom: 'Mohamed Karray',
    poste: "Chef d'équipe Développement",
    dateNaissance: '19 nov. 1987',
    nationalite: 'Tunisienne',
    matricule: 'CT-0102',
    typeContrat: 'CDI',
    dateEmbauche: '15 mars 2019',
    salaireBrut: 2600.0,
    email: 'manager@carthagetech.tn',
    telephone: '+216 25 333 444',
    adresse: 'Rue de la Liberté, 8050 Hammamet, Tunisie',
    documents: ['CV', 'CIN', 'Contrat de travail'],
  ),
  Employe(
    nom: 'Sami Ben Ali',
    poste: 'Développeur Mobile',
    dateNaissance: '14 mars 1993',
    nationalite: 'Tunisienne',
    matricule: 'CT-0248',
    typeContrat: 'CDI',
    dateEmbauche: '4 sept. 2021',
    salaireBrut: 1200.0,
    email: 'employe@carthagetech.tn',
    telephone: '+216 20 123 456',
    adresse:
        'Rue Sidi Abdelkader, Hammamet Nord, 8050 Hammamet, Gouvernorat de Nabeul, Tunisie',
    documents: ['CV', 'CIN', 'Contrat de travail'],
  ),
  Employe(
    nom: 'Yassine Trabelsi',
    poste: 'Développeur Web',
    dateNaissance: '3 juil. 1995',
    nationalite: 'Tunisienne',
    matricule: 'CT-0251',
    typeContrat: 'CDD',
    dateEmbauche: '1 oct. 2022',
    salaireBrut: 1100.0,
    email: 'yassine@carthagetech.tn',
    telephone: '+216 29 555 666',
    adresse: 'Rue Ibn Khaldoun, 8000 Nabeul, Tunisie',
    documents: ['CV', 'CIN', 'Contrat de travail'],
  ),
  Employe(
    nom: 'Amel Gharbi',
    poste: 'Analyste Données',
    dateNaissance: '28 janv. 1994',
    nationalite: 'Tunisienne',
    matricule: 'CT-0260',
    typeContrat: 'CDI',
    dateEmbauche: '12 janv. 2023',
    salaireBrut: 1300.0,
    email: 'amel@carthagetech.tn',
    telephone: '+216 24 777 888',
    adresse: 'Rue Farhat Hached, 8050 Hammamet, Tunisie',
    documents: ['CV', 'CIN', 'Contrat de travail'],
  ),
  Employe(
    nom: 'Nour Mejri',
    poste: 'Ingénieure Qualité',
    dateNaissance: '9 déc. 1996',
    nationalite: 'Tunisienne',
    matricule: 'CT-0272',
    typeContrat: 'CDI',
    dateEmbauche: '5 juin 2023',
    salaireBrut: 1150.0,
    email: 'nour@carthagetech.tn',
    telephone: '+216 27 999 000',
    adresse: 'Avenue de la République, 4000 Sousse, Tunisie',
    documents: ['CV', 'CIN', 'Contrat de travail'],
  ),
];
