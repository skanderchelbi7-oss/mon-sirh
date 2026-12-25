const moisCourts = [
  'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
  'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'
];

const moisLongs = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
  'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
];

/// 5 janv. 2027
String fmtDate(DateTime d) => '${d.day} ${moisCourts[d.month - 1]} ${d.year}';

/// 5 janvier 2027
String fmtDateLongue(DateTime d) =>
    '${d.day} ${moisLongs[d.month - 1]} ${d.year}';

/// 5 janv. 2027  ou  5 janv. 2027 → 8 janv. 2027
String fmtPeriode(DateTime a, DateTime b) =>
    memeJour(a, b) ? fmtDate(a) : '${fmtDate(a)} → ${fmtDate(b)}';

/// 5–8 janv.
String fmtPeriodeCourte(DateTime a, DateTime b) {
  if (memeJour(a, b)) return '${a.day} ${moisCourts[a.month - 1]}';
  if (a.month == b.month && a.year == b.year) {
    return '${a.day}–${b.day} ${moisCourts[a.month - 1]}';
  }
  return '${a.day} ${moisCourts[a.month - 1]}–${b.day} ${moisCourts[b.month - 1]}';
}

/// Date sans l'heure (minuit local)
DateTime sansHeure(DateTime d) => DateTime(d.year, d.month, d.day);

bool memeJour(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Nombre de jours entre deux dates, début et fin inclus
int nbJours(DateTime debut, DateTime fin) =>
    DateTime.utc(fin.year, fin.month, fin.day)
        .difference(DateTime.utc(debut.year, debut.month, debut.day))
        .inDays +
    1;

/// 1200 -> "1 200"   |   1035.348 (3 décimales) -> "1 035,348"
String fmtMontant(num v, {int decimales = 0}) {
  final s = v.toStringAsFixed(decimales);
  final parts = s.split('.');
  final entier = parts[0]
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');
  return decimales == 0 ? entier : '$entier,${parts[1]}';
}

/// "Sami Ben Ali" -> "SB"
String initialesDe(String nom) => nom
    .split(' ')
    .where((p) => p.isNotEmpty)
    .map((p) => p[0])
    .take(2)
    .join()
    .toUpperCase();

/// Jours fériés tunisiens à date fixe (clé : jour-mois)
const _feries = {
  '1-1': "Nouvel An",
  '14-1': 'Fête de la Révolution et de la Jeunesse',
  '20-3': "Fête de l'Indépendance",
  '9-4': 'Journée des Martyrs',
  '1-5': 'Fête du Travail',
  '25-7': 'Fête de la République',
  '13-8': 'Fête de la Femme',
  '15-10': "Fête de l'Évacuation",
};

String? nomFerie(DateTime d) => _feries['${d.day}-${d.month}'];
