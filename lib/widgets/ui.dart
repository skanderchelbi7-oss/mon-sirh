import 'package:flutter/material.dart';
import '../models/conge.dart';
import '../utils/format.dart';

const kPrimary = Color(0xFF1E6FD9);
const kInk = Color(0xFF0F1F3D);
const kMuted = Color(0xFF5B6B86);
const kLine = Color(0xFFE3ECF8);
const kPaleBlue = Color(0xFFEAF3FF);

/// Fond dégradé bleu clair -> blanc, comme la maquette
class FondDegrade extends StatelessWidget {
  final Widget child;
  const FondDegrade({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [kPaleBlue, Colors.white],
        ),
      ),
      child: child,
    );
  }
}

/// Carte blanche à bordure fine
Widget carte(
  Widget child, {
  EdgeInsets? padding,
  EdgeInsets? margin,
  Color? color,
}) {
  return Container(
    margin: margin ?? const EdgeInsets.only(bottom: 12),
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: kLine),
    ),
    child: child,
  );
}

Widget titreSection(String t) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(t,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
    );

Color couleurStatut(StatutConge s) {
  switch (s) {
    case StatutConge.enAttente:
      return const Color(0xFFE88A00);
    case StatutConge.approuvee:
      return const Color(0xFF1E9E5A);
    case StatutConge.refusee:
      return const Color(0xFFD93A3A);
  }
}

class StatutBadge extends StatelessWidget {
  final StatutConge statut;
  const StatutBadge(this.statut, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = couleurStatut(statut);
    final label = Conge(
      id: '',
      employeEmail: '',
      employeNom: '',
      type: '',
      debut: DateTime(2000),
      fin: DateTime(2000),
      statut: statut,
    ).statutLabel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style:
              TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

/// Avatar rond bleu avec les initiales
class AvatarInitiales extends StatelessWidget {
  final String nom;
  final double radius;
  const AvatarInitiales(this.nom, {super.key, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: kPrimary,
      child: Text(
        initialesDe(nom),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}

/// Petite carte de statistique (icône, libellé, valeur)
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String valeur;
  final VoidCallback? onTap;
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.valeur,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: kPrimary),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 11, color: kMuted)),
            const SizedBox(height: 6),
            Text(valeur,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
